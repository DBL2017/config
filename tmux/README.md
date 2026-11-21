# 配置tmux说明

## 源码编译安装tmux

```sh
git clone https://github.com/tmux/tmux.git
./configure --prefix=~/usr
make install
```

## 安装TPM

```sh
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```

## 配置生效

```sh
ln -sf ~/projects/config/tmux/.tmux.conf ~/.tmux.conf
```

## 安装插件

启动 tmux 后按 `Ctrl-b` 再按大写 `I`（`Prefix + I`）。配置底部的 `run '~/.tmux/plugins/tpm/tpm'` 会加载 TPM；按键会下载插件。

重载配置：`tmux source-file ~/.tmux.conf`

## 自定义脚本处理

```sh
mkdir -p ~/.tmux/bin
ln -sf ~/projects/config/tmux/bin/focus-pane-resize.sh ~/.tmux/bin/focus-pane-resize.sh
```
