# Personal Academic Homepage

这是一个面向 GitHub Pages 的轻量 Jekyll 个人学术主页。

## 更新个人信息

基础信息集中维护在 `_data/profile.yml`：

- 姓名、邮箱、头像路径
- 教育经历
- 实习经历
- 研究方向
- 外部链接

头像建议放在 `assets/img/avatar.jpg` 或 `assets/img/avatar.png`，然后把 `_data/profile.yml` 里的 `avatar` 改成对应路径。

## 本地编译与预览

第一次运行前安装依赖：

```bash
bundle install --path vendor/bundle
```

编译静态文件：

```bash
scripts/build.sh
```

本地预览：

```bash
scripts/serve.sh
```

然后打开 `http://127.0.0.1:4000`。

## 新增项目

在 `_projects/` 下新增一个 Markdown 文件，例如：

```text
_projects/my-project.md
```

文件头部使用 YAML front matter：

```yaml
---
title: "项目标题"
subtitle: "一句话说明项目"
period: "2025.03 - 2025.08"
role: "负责人 / 核心开发 / 研究实习生"
status: "已完成"
sort_order: 3
tags: ["LLM", "Agent", "Evaluation"]
summary: "项目摘要。"
problem: "这个项目要解决什么问题。"
approach: "你的方法和技术路线。"
impact: "结果、指标、论文、开源、业务影响等。"
talking_points:
  - "面试讲解点 1"
  - "面试讲解点 2"
links:
  - label: "GitHub"
    url: "https://github.com/..."
---
```

front matter 下方继续写 Markdown 正文即可。

## 新增主页板块

如果之后想新增“论文”“荣誉”“开源贡献”等板块，可以在 `_sections/` 下新增 Markdown 文件：

```yaml
---
title: "论文"
order: 10
---

这里写 Markdown 内容。
```

首页会按 `order` 从小到大自动显示这些板块。

## GitHub Pages 设置

仓库推送到 `main` 后，在 GitHub 仓库设置：

- Settings -> Pages
- Source: `Deploy from a branch`
- Branch: `main`
- Folder: `/root`

Jekyll 是 GitHub Pages 原生支持的静态站点生成器，因此这个项目不需要额外的 GitHub Actions workflow。
