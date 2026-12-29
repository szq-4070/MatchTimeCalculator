# 构建说明

## 本地构建

### 环境要求

- Mac 电脑
- Xcode 15 或更高版本
- iOS / iPadOS 17.0 或更高版本的真机或模拟器
- Apple ID；如需导出可长期使用的 Ad Hoc IPA，需要 Apple Developer Program 会员资格

### 打开工程

1. 解压工程包。
2. 双击 `MatchTimeCalculator.xcodeproj`。
3. 在 Xcode 左侧选中根项目。
4. 在 `Signing & Capabilities` 中选择你的 Team。
5. 主应用 Bundle ID 已设置为：

   ```text
   com.ziqi.MatchTimeCalculator
   ```

6. 实时活动扩展 Bundle ID 已设置为：

   ```text
   com.ziqi.MatchTimeCalculator.LiveActivity
   ```

如证书和描述文件冲突，可保留自动签名，让 Xcode 自动修正。

### 在真机上运行

1. 使用数据线连接 iPhone 或 iPad。
2. 在运行目标中选择你的设备。
3. 点击 `Product` → `Run`。

首次运行时，iPhone 或 iPad 需要在 `设置` → `通用` → `VPN与设备管理` 中信任开发者证书。

### 导出 IPA

1. 选择 `Product` → `Archive`。
2. 归档完成后，在 Organizer 中选择该归档。
3. 点击 `Distribute App`。
4. 选择 `Ad Hoc` 或 `Release Testing`。
5. 选择你的签名证书和描述文件。
6. 点击 `Export`，导出的文件夹中会出现 `.ipa` 文件。

## GitHub Actions 云端构建

工程包含：

```text
.github/workflows/build-ipa.yml
```

该工作流支持在 GitHub 的 macOS 环境中自动构建并导出 IPA。

### 建议配置的 Secrets

进入仓库 `Settings` → `Secrets and variables` → `Actions`，添加：

| Secret | 说明 |
|---|---|
| `TEAM_ID` | Apple Developer Team ID |
| `APPSTORE_CONNECT_KEY_ID` | App Store Connect API Key ID |
| `APPSTORE_CONNECT_ISSUER_ID` | App Store Connect API Issuer ID |
| `APPSTORE_CONNECT_PRIVATE_KEY` | App Store Connect API 私钥内容 |

### 运行方式

1. 将工程推送到 GitHub 仓库。
2. 打开仓库的 `Actions`。
3. 选择 `Build Ad Hoc IPA`。
4. 点击 `Run workflow`。
5. 构建完成后，在运行结果中下载 `MatchTimeCalculator-IPA` 工件。

## 自签使用提示

- 个人免费 Apple ID 签名的应用通常有较短的有效期，到期后需要重新签名。
- Ad Hoc 签名适合你自己的已注册设备，不需要上传 App Store。
- 灵动岛和实时活动需要 iPhone 14 Pro 或更新机型；其他 iPhone 会显示在锁定屏幕。
- 如果灵动岛没有立即出现，请确认系统设置中没有限制该应用的通知和实时活动。

## 常见问题

### Archive 时报签名错误

检查：

- Team 是否正确。
- Bundle ID 是否与其他证书冲突。
- 实时活动扩展是否使用主应用 Bundle ID 的子 ID。
- 是否选择了正确的 Ad Hoc 描述文件。

### 灵动岛不显示

检查：

- 设备是否为支持灵动岛的 iPhone。
- 系统版本是否不低于 iOS 17。
- 应用通知权限是否已开启。
- 开始比赛后是否处于计时状态。

### CSV 导出乱码

CSV 已写入 UTF-8 BOM，Excel for Mac、Numbers 和大多数表格应用都能直接识别。若仍异常，请使用 Numbers 或 WPS 打开。
