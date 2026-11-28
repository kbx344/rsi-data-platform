# rsi-data-platform（前端项目）

第四周任务的前端：基于 rsi-flow 平台页面，接入十道长上下文题的**人工编排画布**，可在页面上按题号切换画布、一键运行、直接看到答案与判定理由。

- 页面：`src/xpages/Login/index.tsx`（题号下拉 + 画布 + 运行按钮 + 结果卡）
- 十题结构：`src/xpages/Login/test/qa_flows.ts`（每题的节点、连线、坐标）
- 与后端契约：`POST http://127.0.0.1:39910/api/engine/flow`，body `{ flowId, params }`

---

## 1. 环境要求

| 项 | 要求 |
|---|---|
| Node.js | **20 或更高**（本项目用 Next 16.2.6） |
| pnpm | 9+（`npm i -g pnpm`） |
| 后端 | 需先启动 rsi-data-spring-boot，占用 39910 |

---

## 2. 必须先准备同级目录的编排框架

`package.json` 里有一条本地依赖：

```json
"@horsecoder/visual-core": "file:../rsi-data-visual"
```

它指向与本项目**同级**的 `rsi-data-visual` 目录——也就是前端编排框架仓库的名字，`git clone` 下来默认就是这个目录名，**不需要改名**：

```bash
cd <你的工作目录>
git clone https://github.com/kbx344/rsi-data-visual.git
git clone https://github.com/kbx344/rsi-data-platform.git
```

结果目录结构必须是：

```
工作目录/
├── rsi-data-visual/     ← 同级，名字必须叫 rsi-data-visual
└── rsi-data-platform/   ← 本项目
```

> `rsi-data-visual` 已经把构建产物 `dist/` 一起提交了，clone 下来直接可用，不必自己 build。若目录名被改过，`pnpm install` 会报找不到本地包 `@horsecoder/visual-core`。

---

## 3. 安装与启动

Windows：

```powershell
cd rsi-data-platform
.\setup-frontend.ps1        # 会自动补 clone visual（若缺）+ pnpm install
pnpm dev
```

手动：

```bash
cd rsi-data-platform
pnpm install
pnpm dev
```

看到 `Ready in ...`、`Local: http://localhost:3000` 后，浏览器打开 <http://localhost:3000>。

---

## 4. 页面怎么用

1. 右上角下拉选择 **Q01–Q10**，画布会自动切换成该题的节点结构（节点名、连线、坐标都不同）；
2. 点 **运行**：向 `http://127.0.0.1:39910/api/engine/flow` 发 POST，`flowId` 与 `params` 取自该题配置；
3. 左下角结果卡显示 `answer`（选项）、`correct`（是否与标准答案一致）、`verdict`（判定理由）。

后端没起来时，结果卡会显示 `Request failed` / 连接被拒绝——先确认 39910 通：

```bash
curl -X POST http://127.0.0.1:39910/api/engine/flow -H "Content-Type: application/json" -d "{\"flowId\":\"FLOW_QA_Q10\",\"params\":{\"qid\":\"Q10\"}}"
```

---

## 5. 十题与 flowId 对应

| 题 | flowId | params | 说明 |
|---|---|---|---|
| Q01 | `FLOW_QA_Q01` | `{"qid":"Q01"}` | Academic hard，404k 词 |
| Q02 | `FLOW_QA_Q02` | `{"qid":"Q02"}` | Multi-Doc / Legal |
| Q03 | `FLOW_QA_STREAM` | `{"qid":"Q03","idleLimit":"3"}` | Code repo，与 Q06/Q08 共用流程 |
| Q04 | `FLOW_QA_TABLE` | `{"qid":"Q04"}` | Table QA |
| Q05 | `FLOW_QA_Q05` | `{"qid":"Q05"}` | Financial |
| Q06 | `FLOW_QA_STREAM` | `{"qid":"Q06","idleLimit":"3"}` | User guide |
| Q07 | `FLOW_QA_Q07` | `{"qid":"Q07"}` | Academic hard |
| Q08 | `FLOW_QA_STREAM` | `{"qid":"Q08","idleLimit":"3"}` | User guide hard |
| Q09 | `FLOW_QA_Q09` | `{"qid":"Q09"}` | Detective，最慢（约 67 秒） |
| Q10 | `FLOW_QA_Q10` | `{"qid":"Q10"}` | 纯代码，约 1.1 秒，**不需要模型 key** |

后端地址可覆盖（换机器 / 换端口时）：

```bash
# .env.local
NEXT_PUBLIC_ENGINE_BASE=http://127.0.0.1:39910
```

---

## 6. 本次改动范围

| 文件 | 内容 |
|---|---|
| `src/xpages/Login/index.tsx` | 重写：题号 Select、`buildView` 渲染、运行按钮、结果卡、`Alert title` 修正 |
| `src/xpages/Login/test/qa_flows.ts` | 新增：十题节点/连线结构表与 `buildView` |
| `app/layout.tsx`、`StandardModelEntity/wrapper.tsx`、`StandardModelLink/wrapper.tsx` | 为画布渲染做的适配 |

---

## 7. 已知问题与注意

1. **不要走 Next dev 的 rewrite 代理**：`next.config` 里 `/flowTesting-core/:path*` 的 rewrite 有 30 秒超时，Q09 这类要跑 65 秒的题会被切断并返回 500。本项目已改为前端**直连** `127.0.0.1:39910`（并让后端开了 CORS）。
2. 前端只负责触发与展示，判对错在后端（抽 `(X)` 与标准答案比对）。
3. 无模型 key 时，除 Q10 外其它题会返回错误信息，属预期。
4. Windows 上 `pnpm install` 可能打印 `Failed to create symlink ... rw@1.3.3 ... os error 2` 并让退出码非零，这是系统未开"开发者模式"导致个别深层依赖无法建软链，**不影响本项目运行**：只要 `node_modules/@horsecoder/visual-core/dist/index.js` 存在，直接 `pnpm dev` 即可。若坚持清零，可开启 Windows 开发者模式后重装。
