---
layout: post
title: "搭建本地 Jekyll 预览环境，仓库迁到 H 盘"
categories: 每日工作
---

> 这一天的工作流水，作为「每日工作」栏目的第一篇。

## 完成的事

1. 装好 Ruby 3.3.13 + MSYS2 DevKit，`bundle install` 通过，39 个 gem 全部就位。
2. 解决本地预览样式 404 的问题：`baseurl` 是 `/blog`，本地跑在根路径会有冲突。
3. 仓库从 C 盘会话目录迁到 `H:\blog`，逐文件哈希校验后删除原目录。
4. 首页改成按栏目分组显示，新增「工作笔记」「每日工作」两个栏目。

## 踩到的坑

- **eventmachine 编译慢**：extconf 要做几十项特性探测，纯 C++ 扩展编了近半小时。中途看日志一直不动，容易误判成卡死。
- **baseurl 与本地预览冲突**：用 `_config.yml,_config.dev.yml` 叠加配置的方式解决，不动线上配置。
- **categories 会改变文章 URL**：Jekyll 默认永久链接里带 `:categories`，加分类等于改链接。用 `permalink` 去掉分类段后，已有文章的地址保持不变。

## 下一步

- 把栏目划分扩展到技术、生活等其他方向。
- 补上站点标题，现在还是主题默认的 `Your awesome title`。
- 考虑改用 GitHub Actions 部署，以便使用 `jekyll-archives` 这类自定义插件。
