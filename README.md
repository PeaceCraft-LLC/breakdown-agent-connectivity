# Breakdown connectivity for AI agents

Give AI agents local evidence for Internet, DNS, Wi-Fi, packet loss, latency, endpoint, browser, API, upload, download, MCP, and cloud-tool failures.

This repository contains the public Agent Skill and setup helpers for [Breakdown](https://breakdown.cloud/), a network health application for Mac and Windows. Breakdown separates LAN, Internet path, and app/service health and exposes bounded evidence through a local MCP server.

## Install

Choose one installation path. For Codex, Claude Code, and other supported agents, use the open Skills CLI:

```sh
npx skills add PeaceCraft-LLC/breakdown-agent-connectivity
```

For Claude Code, install the same skill as a native plugin instead:

```sh
claude plugin marketplace add PeaceCraft-LLC/breakdown-agent-connectivity
claude plugin install breakdown-connectivity@breakdown
```

### Cursor

This repository is packaged as a standard Agent Plugin and is eligible for Cursor marketplace submission. See Cursor's official [plugin submission instructions](https://cursor.com/docs/reference/plugins#submitting-a-plugin).

Other Agent Skills-compatible environments can install [`skills/breakdown-connectivity`](skills/breakdown-connectivity) through their supported skill mechanism.

## What the skill does

Once loaded, the skill can:

- Recognize tasks where connectivity evidence may be useful.
- Work with an already connected Breakdown MCP server.
- Download and open the signed Breakdown installer when the app is absent.
- Open Breakdown and configure its installed MCP bridge for Codex or Claude Code.
- Provide a configuration fragment for other stdio MCP clients.

Breakdown requires macOS 13 or later or Windows 11 24H2 or later on x64. The application must be running when an MCP client uses its installed bridge.

## Links

- [Download Breakdown](https://breakdown.cloud/download/mac)
- [Breakdown for AI agents](https://breakdown.cloud/for-agents/)
- [Privacy](https://breakdown.cloud/privacy/)
- [Terms](https://breakdown.cloud/terms/)

## Maintainers

For every release, bump the matching `version` in both [`plugin.json`](plugin.json) and [`.claude-plugin/plugin.json`](.claude-plugin/plugin.json).
