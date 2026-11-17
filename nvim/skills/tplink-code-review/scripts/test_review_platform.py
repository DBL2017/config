"""Platform I/O regressions; native Windows exercises the real Win32 DACL."""

import errno
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import Mock, patch

import review_platform
from review_platform import atomic_write, private_directory, record_lock, sync_directory


class PlatformTests(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory()
        self.addCleanup(self.temporary.cleanup)
        self.root = Path(self.temporary.name)

    def test_windows_lock_serializes_readers_and_unlocks_on_exception(self):
        msvcrt = Mock(LK_LOCK=1, LK_UNLCK=0)
        offsets = []
        msvcrt.locking.side_effect = lambda fd, mode, size: offsets.append(
            (os.lseek(fd, 0, os.SEEK_CUR), mode, size))
        with patch.object(review_platform, "WINDOWS", True), patch.dict(
                sys.modules, {"msvcrt": msvcrt, "fcntl": None}):
            with self.assertRaisesRegex(ValueError, "interrupted"):
                with record_lock(self.root / "record.lock", exclusive=False):
                    raise ValueError("interrupted")
        self.assertEqual(offsets, [(0, 1, 1), (0, 0, 1)])

    def test_failed_windows_lock_never_enters_operation(self):
        msvcrt = Mock(LK_LOCK=1, LK_UNLCK=0)
        msvcrt.locking.side_effect = OSError(errno.EACCES, "lock refused")
        with patch.object(review_platform, "WINDOWS", True), patch.dict(
                sys.modules, {"msvcrt": msvcrt, "fcntl": None}):
            with self.assertRaisesRegex(OSError, "lock refused"):
                with record_lock(self.root / "record.lock"):
                    self.fail("An unlocked operation must not run")
        self.assertEqual(msvcrt.locking.call_count, 1)

    def test_real_lock_excludes_another_process_and_is_released(self):
        script = """
import errno
from pathlib import Path
import sys
with Path(sys.argv[1]).open("a+b") as handle:
    try:
        if sys.platform == "win32":
            import msvcrt
            msvcrt.locking(handle.fileno(), msvcrt.LK_NBLCK, 1)
        else:
            import fcntl
            fcntl.flock(handle, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except OSError as error:
        if error.errno not in (errno.EACCES, errno.EAGAIN, errno.EDEADLK):
            raise
        print("blocked")
    else:
        print("acquired")
"""
        path = self.root / "record.lock"

        def probe():
            result = subprocess.run(
                [sys.executable, "-c", script, str(path)], capture_output=True,
                encoding="utf-8", timeout=10)
            self.assertEqual(result.returncode, 0, result.stderr)
            return result.stdout.strip()

        with record_lock(path):
            self.assertEqual(probe(), "blocked")
        self.assertEqual(probe(), "acquired")

    def test_atomic_write_preserves_exact_utf8_bytes(self):
        path = self.root / "report.md"
        path.write_bytes(b"old\n")
        content = "\u8bc4\u5ba1\u72b6\u6001\n".encode("utf-8")
        atomic_write(path, content)
        self.assertEqual(path.read_bytes(), content)
        self.assertEqual(list(self.root.iterdir()), [path])

    def test_failed_flush_preserves_destination_and_removes_temporary(self):
        path = self.root / "review.json"
        path.write_bytes(b"original")
        with patch("review_platform.os.fsync", side_effect=OSError("flush refused")):
            with self.assertRaisesRegex(OSError, "flush refused"):
                atomic_write(path, b"replacement")
        self.assertEqual(path.read_bytes(), b"original")
        self.assertEqual(list(self.root.iterdir()), [path])

    def test_windows_directory_sync_explicitly_reports_weaker_durability(self):
        with patch.object(review_platform, "WINDOWS", True), patch(
                "review_platform.os.open") as opened, patch(
                    "review_platform.os.fsync") as flushed:
            with self.assertWarnsRegex(RuntimeWarning, "power-loss durability"):
                sync_directory(self.root)
        opened.assert_not_called()
        flushed.assert_not_called()

    @unittest.skipIf(review_platform.WINDOWS, "POSIX directory fsync")
    def test_failed_posix_directory_sync_closes_descriptor(self):
        with patch("review_platform.os.open", return_value=123), patch(
                "review_platform.os.fsync", side_effect=OSError("sync refused")), patch(
                    "review_platform.os.close") as closed:
            with self.assertRaisesRegex(OSError, "sync refused"):
                sync_directory(self.root)
        closed.assert_called_once_with(123)

    def test_failed_windows_acl_is_not_ignored(self):
        path = self.root / "artifacts"
        with patch.object(review_platform, "WINDOWS", True), patch(
                "review_platform._windows_private_directory",
                side_effect=PermissionError("DACL refused")):
            with self.assertRaisesRegex(PermissionError, "DACL refused"):
                private_directory(path)
        self.assertEqual(list(path.iterdir()), [])

    @unittest.skipUnless(review_platform.WINDOWS, "Native Windows DACL")
    def test_windows_directories_and_children_have_only_private_inheritable_acl(self):
        import ctypes
        from ctypes import wintypes

        kernel = ctypes.WinDLL("kernel32", use_last_error=True)
        security = ctypes.WinDLL("advapi32", use_last_error=True)
        kernel.LocalFree.argtypes = [wintypes.HLOCAL]
        kernel.LocalFree.restype = wintypes.HLOCAL
        security.GetNamedSecurityInfoW.argtypes = [
            wintypes.LPWSTR, ctypes.c_int, wintypes.DWORD, wintypes.LPVOID,
            wintypes.LPVOID, wintypes.LPVOID, wintypes.LPVOID,
            ctypes.POINTER(wintypes.LPVOID)]
        security.GetNamedSecurityInfoW.restype = wintypes.DWORD
        security.ConvertSecurityDescriptorToStringSecurityDescriptorW.argtypes = [
            wintypes.LPVOID, wintypes.DWORD, wintypes.DWORD,
            ctypes.POINTER(wintypes.LPWSTR), wintypes.LPVOID]
        security.ConvertSecurityDescriptorToStringSecurityDescriptorW.restype = wintypes.BOOL

        directory = self.root / "private"
        private_directory(directory)
        child = directory / "source.txt"
        child.write_bytes(b"private source")
        for path in (directory, child):
            with self.subTest(path=path):
                descriptor = wintypes.LPVOID()
                error = security.GetNamedSecurityInfoW(
                    str(path), 1, 4, None, None, None, None, ctypes.byref(descriptor))
                if error:
                    raise ctypes.WinError(error)
                result = wintypes.LPWSTR()
                try:
                    if not security.ConvertSecurityDescriptorToStringSecurityDescriptorW(
                            descriptor, 1, 4, ctypes.byref(result), None):
                        raise ctypes.WinError(ctypes.get_last_error())
                    dacl = result.value
                    self.assertEqual(dacl.count("(A;"), 2, dacl)
                    self.assertIn(";;;SY)", dacl)
                    if path == directory:
                        self.assertTrue(dacl.startswith("D:P"), dacl)
                        self.assertEqual(dacl.count(";OICI;"), 2, dacl)
                finally:
                    if result:
                        kernel.LocalFree(result)
                    kernel.LocalFree(descriptor)


if __name__ == "__main__":
    unittest.main()
