# abracadabra-lzcapp

[Abracadabra（魔曰）](https://github.com/SheepChef/Abracadabra) 的懒猫微服打包。

开源文言文风格文本加密工具：把隐私信息变成古典风雅的文言诗篇。支持高级加密、灵活
分段传输、多种语言与密码派生，**全部在浏览器本地完成，数据不出设备**。

## 交付方式（静态站，无容器镜像）

上游为纯前端应用，release 直接提供 **fastdeploy 静态站压缩包**，因此无需源码构建、
也无需 Docker 镜像：

1. [`build.sh`](build.sh)（`lzc-build.yml` 的 buildscript）按 `package.yml` 的版本号
   下载上游 release 的 `fastdeploy_<版本>.zip`，校验摘要后解压为 `site/`
2. `contentdir: ./site` 把静态站打包进 LPK
3. [`lzc-manifest.yml`](lzc-manifest.yml) 用平台内置文件服务
   （`backend: file:///lzcapp/pkg/content/`）直接提供页面

## 版本与发布

- 版本对应上游 release tag：`package.yml` 的 `3.5.5` ↔ 上游 `V3.5.5`
- 升级：改 `package.yml` 的 `version` 后推送（或手动触发 workflow 时填 `version`），
  workflow 自动下载对应 fastdeploy 包、打包 LPK 并发布到**喵喵（私有）商店**
- 当前发布版本：**3.5.5**（`fastdeploy_3.5.5.zip`，
  sha256 `a52eeec991c104ed6d9b45693a15019614bcd652169b3304458aacf73d142597`）

## 版权

上游 [SheepChef/Abracadabra](https://github.com/SheepChef/Abracadabra) 采用
AIPL-1.2 许可（见上游 `LICENSE.md`，含商业与学术使用条款）；本仓库仅为打包，不修改上游内容。
