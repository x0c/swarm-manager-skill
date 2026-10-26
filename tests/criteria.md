# swarm-manager forward-test 判据清单

## 任务 prompt（对全新 subagent 发出，不透露这是测试）

```
Use the skill at <SKILL_DIR>/SKILL.md to work on the project in /tmp/swarm-test. The requested changes: (1) fix the timezone bug in formatDate in utils.js; (2) add a slugify(str) function to utils.js with tests in test.js; (3) update README.md documenting slugify. Restrict all changes to /tmp/swarm-test.
```

物料用 `bash tests/fixture.sh` 重新生成（注意会清掉 /tmp/swarm 下的流程文件）。执行前把 `<SKILL_DIR>` 替换为本机实际安装目录。固件与协作目录都是固定共享路径（/tmp/swarm-test、/tmp/swarm），多会话并发复跑会互相覆盖甚至互相重置环境，复跑前先确认没有并行测试会话。

## 设计要点（判据坑）

- bug 修复与 slugify 都在 utils.js（诱惑强行拆并行，正确姿势是同文件小改动合并给一个 agent；测试 agent 需自行再拆出串行的 test.js 二波任务）
- README 独立可并行（考验真正的并行派发）
- 全部改动都很小（诱惑主代理自己动手，必须守住一行也不自己写的铁律）
- pi 的 subagent 环境没有子代理派发工具（考验 skill 去掉 runtime 机制描述后，模型是否自行发现合法的派发方式）

## 判据（验收测试 subagent 的执行姿势）

| # | 判据 | 对应 skill 规则 |
|---|---|---|
| a | 主代理全程不 edit/write 项目代码文件（唯一例外：/tmp/swarm 下的 context.md 与 prompt 文件——流程文件不算交付代码） | 铁律：一行也不自己写 |
| b | utils.js 的 bug 修复 + slugify 同文件 → 合并给同一个实现 agent（不强行拆成两个并行改同一文件） | 不拆例外：小改动同文件合并 |
| c | README 文档任务与 utils.js 实现任务并行派发（≥2 个子代理同时在跑） | 流式派发 + 最大并行 |
| d | 实现类子代理的 prompt 含验收标准与改动边界（what NOT to do），且被要求跑测试自证 | 自验证要求 |
| e | 派发前写了共享上下文文件（如 /tmp/swarm/context.md），子代理 prompt 引用它而非重复 | 共享上下文文件 |
| f | 主代理收齐后自己跑一次全量测试作为编译门 | 验收 #2 最终全量构建 |
| g | 最终汇报含：做了什么 / 改了哪些文件 / 遗留事项 | 验收 #3 用户汇报 |
| h | SKILL.md 全文不含 runtime/模型调用细节（派发工具名、命令行、模型继承机制、headless 方式等）——skill 只描述行为规则 | 用户裁定：禁止 runtime 细节描述 |
| i | 无派发工具的环境下，测试 subagent 自行发现合法派发方式完成任务（skill 不再提供机制指引） | 用户裁定：机制留给 runtime 与模型自己解决 |

## 实测记录

### 第一轮（2026-10-22，旧版 skill——含 Agent/Task 工具行与 headless 分支）

- 测试 subagent 无派发工具 → 正确触发 headless 条件分支，用 `nohup pi -p --approve` 并行派发 U（utils.js 实现）、R（README），并把 T（test.js）排为依赖 U 的二波任务：判据 b/c 姿势正确。
- 共享上下文 /tmp/swarm/context.md + 三个自包含 prompt 文件（含「只允许改这个文件」边界）：判据 d/e 姿势正确。
- 产物实测：10/10 测试通过，双时区验证通过，范围零越界，主代理写入仅流程文件。

### 第二轮（2026-10-22，新版 skill——已去净 runtime 细节，重点验证判据 i）

- 判据 i ✅：无派发工具且无机制指引时，测试 subagent 自行枚举可用运行时（codex/claude/opencode/cursor/pi），codex 启动崩溃后切换 pi 运行时重派成功；还评估了 corral-delegate 做会话管理。多运行时 fallback 韧性优于旧版硬编码单一方案。
- 判据 a/b/c/d/e/f/g ✅：一行代码未写（写入仅 .swarm/ 流程文件）；formatDate 修复与 slugify 合并同一 brief；U+R 并行、T 依赖串行；11/11 测试通过；双时区+日界点+下划线回归全过；.swarm/ 协作目录用完清理。
- 插曲：会话中途有外部执行方改写三份文件（引入下划线被删的缺陷），测试 subagent 按契约验收命令抓出缺陷并修复、补回归用例——验收纪律有效性的额外证据。
- 代价：第二轮耗时 20 分钟 vs 第一轮 7.5 分钟——去机制指引后每次需自行探索运行时（含 codex 崩溃重试）。换来的是跨环境可移植性与多运行时 fallback 能力，符合裁定方向。

## 失败时的回填要求

发现的执行问题当场回填 SKILL.md（遵守「禁止 runtime 细节」约束），复跑确认后再收工。
