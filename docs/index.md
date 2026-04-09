# CRISPR 筛选最佳实践系列

这套站点来自 CRISPR 筛选最佳实践教程，主题是 HeLa 细胞 Brunello 文库 CRISPRko 筛选数据集。

## 这版网页包含什么

- 共 6 篇正文页面，覆盖从原始 FASTQ 到审稿人常见问题。
- 当前正文中嵌入了 20 张结果图。
- 页面源码和部署配置与 GitHub Pages 对齐。

## 开始阅读

<div class="grid cards" markdown>

- [:material-book-open-page-variant: CRISPR 筛选最佳实践（一）：MAGeCK 分析——从 sgRNA 计数到必需基因](series/01.md)
  CRISPR 全基因组筛选（genome wide CRISPR screen）是功能基因组学的利器——通过一次实验就能同时测试上万个基因的功能。但拿到测序数据之后呢？怎样从几万条 sgRNA 的计数数据中，找到对细胞存活真正重要的基因？
- [:material-book-open-page-variant: CRISPR 筛选最佳实践系列（二）：MAGeCK MLE + VISPR——复杂实验设计与交互可视化](series/02.md)
  上一篇的 mageck test 解决了最简单的场景——T0 vs T14，两组比较。但真实的 CRISPR 筛选项目经常比这复杂得多：
- [:material-book-open-page-variant: CRISPR 筛选最佳实践系列（三）：MAGeCKFlute 整合分析——基因筛选的全景图](series/03.md)
  前两篇我们拿到了基因列表——1,204 个 essential genes、3 个 enriched genes。但列表本身只是起点。审稿人会追问三个层面的问题：
- [:material-book-open-page-variant: CRISPR 筛选最佳实践系列（四）：CRISPRi/CRISPRa 筛选分析策略——不切 DNA 的基因扰动](series/04.md)
  前三篇我们一直在用 CRISPR knockout （CRISPRko）——Cas9 切割 DNA 双链，细胞修复时引入 indel，导致基因功能丧失。这是最经典的方式，但它有局限：
- [:material-book-open-page-variant: CRISPR 筛选最佳实践系列（五）：药物-基因互作筛选与合成致死分析——一加一大于二](series/05.md)
  前四篇我们一直在做"单因素筛选"——在一个条件下，哪些基因 essential / enriched。但精准肿瘤学最核心的问题是一个 双因素问题 ：
- [:material-book-open-page-variant: CRISPR 筛选最佳实践系列（六）：发表级图表与审稿人常见问题——最后一公里](series/06.md)
  分析跑完了，结果也有了——但投稿前还有两件事决定论文的命运： 图表的质量 和 对审稿人问题的准备 。

</div>

## 使用方式

- 左侧导航按章节阅读。
- 顶部搜索可直接检索工具名、参数名和图表位置。
- 如果你想复用这套站点骨架，bundle 中已经包含 `mkdocs.yml` 和 GitHub Pages workflow。

## 结果图索引

结果图汇总见 [图表总览](figures.md)。