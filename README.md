# CodeMate

鸿蒙原生代码片段编辑器，基于 ArkTS 开发，支持手机端轻量级代码编写与管理。

## 功能

- **代码编辑** — 深色主题等宽字体编辑区，行数/字符数实时统计
- **文件管理** — 新建、保存、清空、最近文件快速切换
- **历史记录** — 查看和管理所有已保存的代码片段
- **暗色主题** — 整套 UI 采用 VS Code 风格暗色设计

## 项目结构

```
entry/src/main/ets/
├── common/
│   ├── models/Types.ets           # 数据模型
│   └── services/CodeStorage.ets   # 数据持久化服务
├── pages/
│   ├── Index.ets                  # 编辑器主页
│   └── HistoryPage.ets            # 历史记录页
├── entryability/EntryAbility.ets  # 应用入口
└── entrybackupability/            # 备份扩展
```

## 技术栈

- 语言：ArkTS
- UI 框架：ArkUI（声明式 UI）
- 数据存储：`@ohos.data.preferences`（KV 键值存储）
- 路由：`@kit.ArkUI` router
- 最低 API：HarmonyOS NEXT (API 12+)

## 开发环境

- DevEco Studio
- HarmonyOS SDK 5.0+

## 构建与运行

1. 用 DevEco Studio 打开项目根目录
2. 等待依赖同步完成
3. 连接设备或启动模拟器
4. 点击运行

## 测试

```bash
# 运行单元测试
ohos测试运行
```

测试框架使用 hypium + hamock。
