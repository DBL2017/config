#!/usr/bin/env node
/**
 * MCP Auth-Fetch Server
 * Reads ~/.confluence_gerrit_checker for per-host credentials,
 * then exposes a `fetch_page` tool that Copilot can call to retrieve
 * authenticated web pages (Confluence, Gerrit, etc.).
 *
 * Protocol: MCP stdio (newline-delimited JSON-RPC 2.0)
 * Dependencies: Node.js built-ins only (no npm required)
 */

"use strict";

const fs = require("fs");
const https = require("https");
const path = require("path");
const rl = require("readline");
const os = require("os");

// ---------------------------------------------------------------------------
// Config loader
// ---------------------------------------------------------------------------

const AUTH_HOSTS = new Set([
    "pdconfluence.tp-link.com",
    "pdjira.tp-link.com",
    "gerrit.hn.tp-link.com",
    "gerrit.cp.tp-link.com",
    "tp-link-global.atlassian.net",
]);

function loadConfig() {
    const cfgPath = path.join(os.homedir(), ".confluence_gerrit_checker");
    const result = new Map(
        ["confluence", "pdjira", "gerrit", "atlassian"].map((name) => [
            name,
            new Map(),
        ]),
    );

    let raw;
    try {
        raw = fs.readFileSync(cfgPath, "utf8");
    } catch (err) {
        process.stderr.write(
            `[mcp-auth-fetch] Credential file could not be read (${err.code || "unknown error"})\n`,
        );
        return result;
    }

    let section = "";
    for (const line of raw.split(/\r?\n/)) {
        const trimmed = line.trim();
        if (!trimmed || trimmed.startsWith("#") || trimmed.startsWith(";"))
            continue;

        const secMatch = trimmed.match(/^\[(.+)\]$/);
        if (secMatch) {
            section = secMatch[1].toLowerCase();
            continue;
        }

        const kvMatch = trimmed.match(/^([^=]+?)\s*=\s*(.+)$/);
        if (kvMatch && section) {
            const key = kvMatch[1].trim();
            const val = kvMatch[2].trim();
            result.get(section)?.set(key.toLowerCase(), val);
        }
    }
    return result;
}

// ---------------------------------------------------------------------------
// Auth header resolver
// ---------------------------------------------------------------------------

function resolveAuth(host, config) {
    switch (host) {
        case "pdconfluence.tp-link.com": {
            const token = config.get("confluence").get("apikey");
            return token ? `Bearer ${token}` : null;
        }
        case "pdjira.tp-link.com": {
            const token = config.get("pdjira").get("token");
            return token ? `Bearer ${token}` : null;
        }
        case "gerrit.hn.tp-link.com":
        case "gerrit.cp.tp-link.com": {
            const credential = config.get("gerrit").get(host);
            return credential?.includes(":")
                ? `Basic ${Buffer.from(credential).toString("base64")}`
                : null;
        }
        case "tp-link-global.atlassian.net": {
            const atlassian = config.get("atlassian");
            const email = atlassian.get("email");
            const token = atlassian.get("token");
            return atlassian.get("host") === host && email && token
                ? `Basic ${Buffer.from(`${email}:${token}`).toString("base64")}`
                : null;
        }
        default:
            return null;
    }
}

// ---------------------------------------------------------------------------
// HTTP fetch helper
// ---------------------------------------------------------------------------

function httpGet(url, authHeader, timeoutMs = 30000) {
    return new Promise((resolve, reject) => {
        const opts = {
            method: "GET",
            headers: {
                "User-Agent": "mcp-auth-fetch/1.0",
                Authorization: authHeader,
            },
            timeout: timeoutMs,
            rejectUnauthorized: true,
        };

        const req = https.request(url, opts, (res) => {
            const chunks = [];
            res.on("error", reject);
            res.on("data", (c) => chunks.push(c));
            res.on("end", () =>
                resolve({
                    status: res.statusCode,
                    body: Buffer.concat(chunks).toString("utf8"),
                }),
            );
        });

        req.on("timeout", () => {
            req.destroy();
            reject(new Error("Request timed out"));
        });
        req.on("error", reject);
        req.end();
    });
}

// ---------------------------------------------------------------------------
// MCP stdio protocol (JSON-RPC 2.0)
// ---------------------------------------------------------------------------

const CONFIG = loadConfig();

function send(obj) {
    process.stdout.write(JSON.stringify(obj) + "\n");
}

function sendResult(id, result) {
    send({ jsonrpc: "2.0", id, result });
}

function sendError(id, code, message) {
    send({ jsonrpc: "2.0", id, error: { code, message } });
}

const TOOLS = [
    {
        name: "fetch_page",
        description:
            "Fetch an allowlisted TP-Link HTTPS page with automatic authentication " +
            "from ~/.confluence_gerrit_checker. " +
            "Returns the raw HTML/text body.",
        inputSchema: {
            type: "object",
            properties: {
                url: {
                    type: "string",
                    description:
                        "The full HTTPS URL on an approved Confluence, Jira, or Gerrit host.",
                },
                max_bytes: {
                    type: "integer",
                    description:
                        "Maximum response bytes to return (default 512000).",
                },
            },
            required: ["url"],
        },
    },
];

async function handleToolCall(id, toolName, args) {
    if (toolName !== "fetch_page") {
        return sendError(id, -32601, `Unknown tool: ${toolName}`);
    }

    const url = args.url;
    const maxBytes = args.max_bytes || 512000;

    if (!url || typeof url !== "string") {
        return sendError(id, -32602, "Missing or invalid 'url' parameter");
    }

    let parsed;
    try {
        parsed = new URL(url);
    } catch {
        return sendError(id, -32602, "Invalid URL");
    }
    if (
        parsed.protocol !== "https:" ||
        !AUTH_HOSTS.has(parsed.hostname) ||
        parsed.port ||
        parsed.username ||
        parsed.password
    ) {
        return sendError(
            id,
            -32602,
            "URL must use an approved HTTPS host, the default port, and no user info",
        );
    }

    const auth = resolveAuth(parsed.hostname, CONFIG);
    if (!auth) {
        return sendResult(id, {
            content: [
                {
                    type: "text",
                    text: `[ERROR] No credentials configured for ${parsed.hostname}`,
                },
            ],
            isError: true,
        });
    }

    let resp;
    try {
        resp = await httpGet(parsed, auth);
    } catch (err) {
        return sendResult(id, {
            content: [{ type: "text", text: `[ERROR] ${err.message}` }],
            isError: true,
        });
    }

    let body = resp.body;
    if (body.length > maxBytes) {
        body =
            body.slice(0, maxBytes) +
            `\n\n[... truncated at ${maxBytes} bytes ...]`;
    }

    sendResult(id, {
        content: [
            {
                type: "text",
                text: `HTTP ${resp.status}\n\n${body}`,
            },
        ],
    });
}

// ---------------------------------------------------------------------------
// Main loop
// ---------------------------------------------------------------------------

const reader = rl.createInterface({
    input: process.stdin,
    crlfDelay: Infinity,
});

reader.on("line", async (line) => {
    if (!line.trim()) return;

    let msg;
    try {
        msg = JSON.parse(line);
    } catch {
        send({
            jsonrpc: "2.0",
            id: null,
            error: { code: -32700, message: "Parse error" },
        });
        return;
    }

    const { id, method, params } = msg;

    // Notifications (no id) — just acknowledge silently
    if (id === undefined || id === null) return;

    switch (method) {
        case "initialize":
            sendResult(id, {
                protocolVersion: "2024-11-05",
                capabilities: { tools: {} },
                serverInfo: { name: "auth-fetch", version: "1.0.0" },
            });
            break;

        case "tools/list":
            sendResult(id, { tools: TOOLS });
            break;

        case "tools/call":
            await handleToolCall(id, params?.name, params?.arguments || {});
            break;

        case "ping":
            sendResult(id, {});
            break;

        default:
            sendError(id, -32601, `Method not found: ${method}`);
    }
});

reader.on("close", () => process.exit(0));

process.stderr.write("[mcp-auth-fetch] server started\n");
