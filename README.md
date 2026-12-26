# 老腾词库 · 现在就出发

《现在就出发》综艺主题的背单词网页（由「拾光词屿」改造），单页应用 + WebView2 单文件 Windows 程序。

## 目录

```
index.html            单页应用（人物立牌、头像、表情包全部内联 base64，可离线打开）
laotengciku.exe       Windows 单文件程序（WebView2 内核，无需安装）
src/Main.cs           WebView2 宿主源码（命名空间 LaoTengCiKu，数据目录 %LOCALAPPDATA%\LaoTengCiKu）
src/make_icon.ps1     程序图标生成脚本
screenshots/          运行截图
```

## 功能

- 首页：节目海报式版面，10 位嘉宾（沈腾、贾冰、黄景瑜、王楚然、白敬亭、金晨、胡先煦、范丞丞、王安宇、宋亚轩），
  每人一张 Q 版透明立牌 + 人设文案 + 本期看点 + 今日行程 + 行囊统计。
- 自习室：单词卡背单词，A/B/C/D 站牌作答；答错随机弹出表情包嘲讽，停留 3 秒。
- 收藏册：选择的「同行嘉宾」卡片墙。
- 学习档案：连对、错词、掌握进度、贴纸统计。
- 词书：四本可切换——高中必备 3,671 词、四级 CET-4 3,846 词、六级 CET-6 5,406 词、IELTS 雅思 5,038 词（词表取自开源词典 ECDICT，含音标与中文释义）；进度存 localStorage。

## 运行

- 直接双击 `laotengciku.exe`（Windows 10/11，自带 WebView2 运行时）。
- 或用浏览器打开 `index.html`。

## 学习记录与重置

- 首次打开是空白状态：出发币、贴纸、已掌握、错词、今日进度全部从 0 开始。
- 记录保存在本机（程序版在 `%LOCALAPPDATA%\LaoTengCiKu`，网页版在浏览器 localStorage），不会跟着安装包一起被复制给别人，换台电脑打开也是新的。
- 想在本机归零：首页「我的行囊」里的「重置记录 ›」，或「学习档案」最下方的「重置学习记录」按钮，确认后立即清空且不可撤销。

## 构建

需要 .NET Framework 4.x 的 `csc.exe` 与 WebView2 SDK（`Microsoft.Web.WebView2.Core.dll` / `.WinForms.dll` / `WebView2Loader.dll`）：

```
csc /target:winexe /platform:x64 /optimize+ /win32icon:app.ico ^
    /resource:index.html,app.html ^
    /resource:WebView2Loader.dll ^
    /resource:Microsoft.Web.WebView2.Core.dll ^
    /resource:Microsoft.Web.WebView2.WinForms.dll ^
    /r:Microsoft.Web.WebView2.Core.dll /r:Microsoft.Web.WebView2.WinForms.dll ^
    /r:System.Windows.Forms.dll /r:System.Drawing.dll /r:System.Core.dll ^
    /out:laotengciku.exe src\Main.cs
```

> 注意：`/resource` 必须用绝对路径，且不能用引号包裹（csc 的 CS2021 会报「文件名太长或无效」）。

## 说明

个人学习工具；节目金句为粉丝整理，仅供学习娱乐，与节目组无关。