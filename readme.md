## 简介

提供更通俗易懂的Proxmox系列产品简体中文翻译。

## 脚本安装（一条命令）

已内置国内 GitHub 加速镜像（ghfast.top → gh-proxy.com → githubproxy.cc → 直连自动回退），无需本地代理。在 Proxmox 主机 root 下执行：

**自动检测已安装的系统**（推荐，一条命令搞定）：

```bash
curl -fsSL https://ghfast.top/https://raw.githubusercontent.com/pvechs/pvechs/main/install.sh | bash
```

**指定单个系统**：把 `pve` 换成 `pbs` / `pmg` / `pdm` 即可。

```bash
curl -fsSL https://ghfast.top/https://raw.githubusercontent.com/pvechs/pvechs/main/install.sh | bash -s -- pve
```

**一次更新全部四个系统**：

```bash
curl -fsSL https://ghfast.top/https://raw.githubusercontent.com/pvechs/pvechs/main/install.sh | bash -s -- all
```

脚本会自动备份原文件为 `.bak`，下载后校验文件完整性（JS 结构 / MO 格式），校验失败不覆盖原文件。执行完刷新网页（Ctrl+F5）即可应用最新中文翻译。

> 如果 ghfast.top 暂时不可用，把命令里的 `ghfast.top` 换成 `gh-proxy.com` 或 `githubproxy.cc` 即可。

## 手动安装

1. PVE: 下载 [pve-lang-zh_CN.js](https://raw.githubusercontent.com/pvechs/pvechs/main/release/pve-lang-zh_CN.js) 放到`/usr/share/pve-i18n`进行替换。

2. PBS: 下载 [pbs-lang-zh_CN.js](https://raw.githubusercontent.com/pvechs/pvechs/main/release/pbs-lang-zh_CN.js) 放到`/usr/share/pbs-i18n`进行替换。

3. PMG: 下载 [pmg-lang-zh_CN.js](https://raw.githubusercontent.com/pvechs/pvechs/main/release/pmg-lang-zh_CN.js) 放到`/usr/share/pmg-i18n`进行替换。

4. PDM: 下载 [catalog-zh_CN.mo](https://raw.githubusercontent.com/pvechs/pvechs/main/release/catalog-zh_CN.mo) 放到`/usr/share/pdm-i18n`进行替换。

然后刷新网页即可应用最新中文翻译。

## 联系我们

各位在使用过程中发现有问题的翻译部分，欢迎和我们反馈（Proxmox中文翻译小组QQ群：189821748，也可以直接提PR/提ISSUE）。我们会及时修正调整。谢谢！
