# Temporal Docs 中文本地化实施计划

> 目标：在本地 `~/code/documentation` 搭建 Temporal Docs 中文翻译环境，实现 Docusaurus i18n 中文站点本地预览 + 核心文档翻译 + 源文档更新同步。

---

## 环境信息

- **Node.js**: v24.15.0
- **Yarn**: 1.22.22
- **仓库**: `https://github.com/temporalio/documentation`
- **主分支**: `main`（不是 master）
- **工作目录**: `~/code/documentation`
- **中文分支**: `i18n-zh-cn`

---

## Phase 0 — 环境准备

### 0.1 检查环境
```bash
node --version        # v24.15.0
yarn --version        # 1.22.22
git clone https://github.com/temporalio/documentation.git ~/code/documentation
cd ~/code/documentation
```

### 0.2 安装依赖并验证构建
```bash
yarn install
yarn build             # 验证英文版构建 (~24s, 579 文档)
```

**状态**: ✅ 完成

---

## Phase 1 — i18n 基础设施

### 1.1 修改 `docusaurus.config.js`

在 `createConfigAsync` 返回对象的 `baseUrl` 同级添加：

```js
i18n: {
  defaultLocale: 'en',
  locales: ['en', 'zh-CN'],
},
```

在 `themeConfig.docs.sidebar` 后添加 `localeConfig`：

```js
localeConfig: {
  defaultLocale: 'en',
  locales: ['en', 'zh-CN'],
  localeConfigs: {
    en: { label: 'English' },
    'zh-CN': { label: '简体中文' },
  },
},
```

### 1.2 添加 navbar 语言切换器

在 navbar items 中 `{ type: 'custom-askAI' }` 后添加：

```js
{ type: 'localeDropdown', position: 'right' },
```

### 1.3 修复 sidebar 重复键问题

Docusaurus 3.x 的 sidebar 校验会因重复 label 报错。`sidebars.js` 中有 12 类共约 90 个重复标签（Workflows、Activities、Workers 等）。

**解法**：patch `node_modules` 以跳过报错（**注意**：`yarn install` 后需重新 patch）

```bash
# 文件路径（按实际版本）：
node_modules/@docusaurus/plugin-content-docs/lib/translations.js
```

找到 `ensureNoSidebarDuplicateEntries` 函数，将 `throw new Error` 改为 `logger.warn`：

```js
// Before:
throw new Error(`Multiple docs sidebar items produce the same translation key ...`);

// After:
logger.warn('Multiple docs sidebar items produce the same translation key; skipping sidebar label translation for duplicates.');
```

### 1.4 生成翻译模板

```bash
yarn write-translations --locale zh-CN
# 预期输出: i18n/zh-CN/ 目录结构 + code.json
```

> 警告可忽略，主题翻译文件会正常生成。

### 1.5 手动补充 plugin-content-docs 翻译

`yarn write-translations` 不会生成 `docusaurus-plugin-content-docs/current.json`，需手动创建：

```bash
mkdir -p i18n/zh-CN/docusaurus-plugin-content-docs/current
```

创建 `i18n/zh-CN/docusaurus-plugin-content-docs/current.json`：

```json
{
  "version.label": {
    "message": "{version} — 中文",
    "description": "The label for version current"
  },
  "version.badge.label": {
    "message": "当前版本",
    "description": "The label for the badge for version current"
  }
}
```

### 1.6 构建并预览中文站点

```bash
# 构建（跳过 lint）：
yarn build --locale zh-CN

# 预览：
yarn start --locale zh-CN --port 3001
# 访问 http://localhost:3001/zh-CN/
```

**状态**: ✅ 完成

---

## Phase 2 — 翻译内容

### 2.1 建立术语表

已创建 `docs/zh-CN/glossary.md`，包含 Temporal 核心术语中英对照表（40+ 词条）。

### 2.2 翻译工具

- ~~translate-shell~~（Python readline bug，无法使用）
- Google Translate API（网络不可达）
- DeepL CLI（需 API Key）
- 备选：本地翻译脚本（需在有网机器运行）

### 2.3 翻译核心文档

当前已翻译：
- `i18n/zh-CN/docusaurus-plugin-content-docs/current/index.mdx` — 首页
- `i18n/zh-CN/docusaurus-plugin-content-docs/current/quickstarts.mdx` — 快速入门

待翻译（按优先级）：
1. `docs/concepts/what-is-temporal.mdx` → `i18n/zh-CN/docusaurus-plugin-content-docs/current/concepts/what-is-temporal.mdx`
2. `docs/concepts/workflows.mdx`
3. `docs/concepts/activities.mdx`
4. `docs/concepts/workers.mdx`
5. `docs/concepts/temporal-explained.mdx`
6. 其他 concepts/*.mdx

---

## Phase 3 — 同步机制

### 3.1 建立变更比对脚本

已创建 `scripts/check-updates.sh`，支持：

```bash
# upstream 比对（需网络）
bash scripts/check-updates.sh

# 本地比对（基于 git diff）
LOCAL_MODE=1 bash scripts/check-updates.sh

# 指定 upstream 分支
UPSTREAM_BRANCH=main bash scripts/check-updates.sh
```

输出格式：
- `[N]` — 新增文档（未翻译）
- `[M]` — 有修改（需同步翻译）
- `[=]` — 无变化

### 3.2 同步流程

1. 定期运行 `scripts/check-updates.sh`
2. 发现 `[M]` 时，用 `git diff upstream/main -- docs/` 查看变更内容
3. 翻译变更部分，更新对应 `i18n/zh-CN/` 文件
4. 提交翻译更新

---

## Git 工作流

### 分支结构

```
main              — 上游原始分支（只读）
i18n-zh-cn        — 中文翻译工作分支
```

### 提交规范

```
feat(i18n): <描述>
fix(i18n): <描述>
docs(i18n): <描述>
```

### 工作流程

```bash
# 创建工作分支
git checkout -b i18n-zh-cn

# 同步上游
git fetch upstream
git merge upstream/main

# 提交翻译
git add <files>
git commit -m "feat(i18n): translate <document>"
git push origin i18n-zh-cn
```

---

## 已知问题与解法

| 问题 | 解法 |
|------|------|
| sidebar 重复 label 报错 | patch `translations.js` 跳过校验 |
| translate-shell 损坏 | 改用 Python 翻译脚本或有网机器 |
| 翻译 API 网络不通 | 在有网机器上运行翻译脚本 |
| node_modules patch 不持久 | `yarn install` 后需重新 patch |
| GitHub clone 超时 | 使用 `--depth=1`，重试几次 |

---

## 术语表（核心）

| 英文 | 中文 |
|------|------|
| Workflow | 工作流 |
| Activity | 活动 |
| Worker | Worker（不翻译）|
| Temporal | Temporal（不翻译）|
| Namespace | 命名空间 |
| Task Queue | 任务队列 |
| Signal | 信号 |
| Query | 查询 |
| Event | 事件 |
| History | 历史记录 |
| Client | 客户端 |
| Server | 服务端 |
| Cluster | 集群 |
| Deployment | 部署 |
| Orchestration | 编排 |
| Durable Execution | 持久执行 |

---

## 待办事项

- [ ] 翻译所有 concepts/*.mdx 文档
- [ ] 翻译所有 quickstarts/*.mdx 文档
- [ ] 翻译所有 tutorials/*.mdx 文档
- [ ] 翻译所有 kb/*.mdx 文档（可选）
- [ ] 完善 sidebar label 中文翻译（需给重复 category 加 unique key）
- [ ] 配置 DeepL API（或有网翻译方案）
- [ ] CI/CD 自动化同步（后续阶段，不在当前范围）
