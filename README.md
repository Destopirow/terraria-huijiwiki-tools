# 灰机泰拉瑞亚 Wiki 维护工具

本项目为灰机泰拉瑞亚 Wiki 的电脑版物品页生成可编辑的 Data 文档，并提供 Lua 信息框原型。当前试点版本为 PC 1.4.6.1。[重建试点项目页](https://terraria.huijiwiki.com/index.php?oldid=5034)

Data 页将经过核验的零值、布尔值和默认值与缺失字段区分开。Wiki 端按稳定标识读取单个物品页面，不需要下载整张数据库。生成的 JSON 和文章正文可在 Wiki 上直接维护。

[下载完整维护源码（ZIP）](terraria-huijiwiki-tools-source.zip)。解压后可查看和运行下文所列目录。

## 运行

使用 Node.js 26。准备有权在本机使用的知识库输入，将 `<知识库目录>` 替换为实际目录。

```powershell
node src/build.mjs build '<知识库目录>' generated/p1
node src/build.mjs validate generated/p1
node --test tests/data.test.mjs
```

如需运行真实输入的重复生成测试，将环境变量 `TERRARIA_KB_TEST` 指向该知识库。Lua 试点需要先生成 Data 文件，再运行 `node tests/prepare-lua.mjs` 和 `lua tests/wiki.test.lua`。

- `src/` 包含本地转换、校验、迁移清点及图标格式试验工具。
- `config/` 定义版本、试点字段证据和命名规则。
- `schema/` 包含物品 Data 页的 JSON Schema。
- `wiki/` 包含 Lua 模块、试验页面与兼容模板候选。
- 本仓不分发原始游戏素材、反编译源码、原始知识库、账号访问资料或完整站点快照。生成目录由本地构建产生。

线上提交请按灰机的[开发者规则](https://www.huijiwiki.com/wiki/帮助:开发者101)和项目页所说明的试点范围执行。

## 许可

仓库内的原创维护代码和配套文档采用 [MIT 许可证](LICENSE)。
