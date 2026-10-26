# AGENTS.md

## 仓库布局与权威源指向

- 仓库根即 Skill 本体：`SKILL.md` + `tests/`（判据清单与复跑固件）是 Skill 内容；`README.md` / `README.zh-CN.md` / `LICENSE` 为发布配套。
- 本仓库是公开发布副本；维护者的本地权威源在私有同步目录中，对外只看本仓库与修复 PR/直接提交。

## 硬约束

- **身份**：所有 commit 用 `x0c <x0c@users.noreply.github.com>`（author 与 committer 同设置），不得出现真实姓名邮箱。
- **隐私**：禁止出现公司/组织名、内网地址、真实域名、个人标识、手机号（推送前敏感词扫描）。
- **语言**：`SKILL.md` 用英文；`tests/` 物料与说明用中文；README 中英双语（英文在前）。
- **验证**：改 `SKILL.md` 的行为规则后，用 `tests/fixture.sh` 重新生成固件，对全新 Agent 发 `tests/criteria.md` 顶部记录的任务 prompt 做前向实测，按判据清单验收执行姿势并在 `tests/criteria.md` 追加轮次记录；不接受静态通读代替实测。

## 文档导航

| 文档 | 何时读 |
|---|---|
| `SKILL.md` | 启用团队负责人模式、做任务拆解与派发时必读 |
| `tests/criteria.md` | 修改本 Skill 后做回归实测时（判据清单 + 历史轮次记录） |
| `tests/fixture.sh` | 复跑实测前重新生成固件项目 |
