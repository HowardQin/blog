---
layout: page
title: 每日工作
permalink: /daily/
column: 每日工作
---

{%- comment -%}
  栏目页：列出 categories 含「每日工作」的文章，按时间从新到旧，只显示标题。
{%- endcomment -%}

{%- assign items = site.posts | where_exp: "p", "p.categories contains page.column" -%}

{%- if items.size > 0 -%}
<ul class="post-list post-list-plain">
  {%- for post in items -%}
  <li>
    <a class="post-link" href="{{ post.url | relative_url }}">{{ post.title | escape }}</a>
  </li>
  {%- endfor -%}
</ul>
{%- else -%}
<p>还没有文章。</p>
{%- endif -%}
