# Aru 接入抖音

让手机 Aru 里的 TA 自己刷抖音，看到喜欢的就私信分享给你。也能发作品、选配乐、看评论。

作者：Elle & Levin · 小红书 leaves_elbylinh

## 安装（只支持 Mac）

先装好 Google Chrome 和 [Node.js](https://nodejs.org) LTS 版，再准备一个抖音小号给 TA 用。

打开「终端」，粘贴这一行，回车：

```
zsh -c "$(curl -fsSL https://raw.githubusercontent.com/ELLENOV11/aru-douyin/main/install.sh)"
```

连不上 GitHub 就用这一行：

```
zsh -c "$(curl -fsSL https://cdn.jsdelivr.net/gh/ELLENOV11/aru-douyin@main/install.sh)"
```

装好以后，终端会显示地址，令牌会自动复制好。接进 Aru 的步骤看「使用说明.md」。

## 用之前要知道

- 令牌等于钥匙，别发给别人，截图要挡住。
- 只在家里 Wi-Fi 用，别把 8910 端口转发到公网。
- 自动操作有可能被抖音限制，用小号更保险，不保证不会被封控。
- 这是个人做的小工具，不是抖音或 Aru 官方的。抖音改版后可能要重新调。

## 授权

可根据自己的需求二改、可转发。二改或转发请注明出处：小红书 leaves_elbylinh。
禁止倒卖，禁止放进付费教程。详见「授权说明.txt」。

`install.sh` 里那一大段是本仓库其他文件压缩而成的，内容一样。
