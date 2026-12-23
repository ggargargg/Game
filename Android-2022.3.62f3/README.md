# Unity 2022.3.62f3 Android 构建工具

适用于 Windows x64。脚本按 Unity Hub 模块清单从 Unity 和 Google 下载 10 个原始安装包，约 1.93 GB。仓库不含安装包。脚本不会运行安装包、修改 Unity 或自动接受许可。使用前请阅读 [Android SDK 条款](https://developer.android.com/studio/terms)和 [Unity 条款](https://unity.com/legal)。

## 下载

下载并解压仓库，或使用 Git 克隆。双击本目录的 **Download.cmd**，文件保存到同级 Downloads 目录。也可以在本目录打开 Windows PowerShell，按需执行以下命令。

```powershell
# 列出模块 ID 和字节数
.\Download.ps1 -List
# 下载全部到指定目录
.\Download.ps1 -OutputDir D:\AndroidPackages
# 只下载 NDK
.\Download.ps1 -Id android-ndk-r23b
# 如需代理，将地址替换为实际的 HTTP 代理
.\Download.ps1 -Proxy http://127.0.0.1:7890
```

如果 Windows 拦截从网络下载的脚本，请先检查来源和脚本内容，确认可信后在文件属性中解除锁定。下载失败时每个包最多尝试三次。再次运行会跳过已通过检查的文件。已有文件检查失败时，请先移走该文件再重试。

每个包都检查长度，ZIP 检查目录是否可读，Unity EXE 检查数字签名。清单中带 integrity 的包还与 Google 仓库或 Unity Hub 提供的摘要比对。其余 ZIP 没有完整哈希校验。官方更新包时，长度或摘要可能变化，请先核实来源。

## 安装

**使用 Unity Hub 安装**。在 Installs 找到 2022.3.62f3，打开齿轮菜单中的 Add modules，勾选 Android Build Support、Android SDK & NDK Tools 和 OpenJDK，阅读许可后安装。Hub 自行下载，无需提前运行脚本。

**使用已下载的安装包**。关闭 Unity，先运行 UnitySetup-Android-Support-for-Editor-2022.3.62f3.exe，选择对应版本的 Unity 安装目录。以下路径均相对于该目录的 Editor/Data/PlaybackEngines/AndroidPlayer。将压缩包解压到临时目录，按表放置内容，避免多套一层文件夹。已有工具请先备份。

| 下载包 | 最终路径示例 |
| --- | --- |
| jdk11.0.14.1-1_*.zip | OpenJDK/bin/java.exe |
| android-ndk-r23b-windows.zip | NDK/source.properties（23.1.7779620） |
| sdk-tools-windows-4333796.zip | SDK/tools/source.properties |
| build-tools_r34-windows.zip | SDK/build-tools/34.0.0/aapt2.exe |
| platform-tools_r32.0.0-windows.zip | SDK/platform-tools/adb.exe |
| platform-34-ext7_r02.zip | SDK/platforms/android-34/android.jar |
| platform-35_r01.zip | SDK/platforms/android-35/android.jar |
| platform-36_r02.zip | SDK/platforms/android-36/android.jar |
| commandlinetools-win-8092744_latest.zip | SDK/cmdline-tools/6.0/bin/sdkmanager.bat |

重新打开 Unity，在 Edit → Preferences → External Tools → Android 检查 JDK、SDK 和 NDK 路径。若工具放在其他目录，手动指定各自的根目录。在 File → Build Settings 切换到 Android，构建一次 APK 验证环境。首次构建可能还需联网获取 Gradle 依赖。
