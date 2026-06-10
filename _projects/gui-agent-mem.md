---
title: "GUI-Agent-Mem：GUI 智能体视觉记忆压缩"
subtitle: "面向 GUI Agent 的 Working Memory 压缩"
period: "2026.03 - 2026.06"
role: "方法设计、工程实现与实验分析"
status: "实习研究项目 / 本地评测"
sort_order: 3
tags:
  - "GUI Agent"
  - "OSWorld"
  - "Visual Memory"
  - "Token Compression"
  - "Evaluation"
summary: "GUI-Agent-Mem 面向多步桌面 GUI 智能体的视觉上下文开销问题，系统研究了 token pruning、multi-resolution history 和 UI token selection 三类压缩方法，并进一步尝试组合策略。项目在 EvoCUA + OSWorld 本地评测链上实现多种压缩方案，通过多次重复运行和 stable success 指标分析 GUI agent 高方差评测下的速度-性能权衡。"
problem: "桌面 GUI 智能体需要在多轮任务中同时参考当前截图和历史截图；随着历史轮数增加，视觉 token 会显著拉长 prompt、增加 ViT 与 LLM 推理成本，而粗暴压缩又可能删除按钮、输入框、菜单状态等关键 UI 线索。"
approach: "研究流程先分别实现和评估 token prune、multi-resolution history 与 UI selection，再将图像级历史分辨率分配和 UI 组件级 token budget 结合，形成 multi-res + UI-selection dynamic budget 的组合策略。"
impact: "项目贡献主要在于系统性探索 GUI agent 压缩方法：实现多条压缩路径，搭建重复评测与稳定性分析流程，并总结不同压缩位置、预算策略和历史记忆组织方式对 GUI agent 成功率与推理效率的影响。"
---

## 背景

GUI 智能体和普通视觉问答的一个关键差异是“记忆”本身很昂贵。模型不只要看当前屏幕，还需要回看前几步点击、输入、窗口切换后的状态变化；如果每一轮都把历史截图以高分辨率塞进上下文，视觉 token 数量会快速增长，ViT 编码和 LLM prefill 都会变成瓶颈。

这个项目围绕 EvoCUA 在 OSWorld 桌面任务上的本地评测链展开，目标不是训练新模型，而是在不改变任务接口的前提下改造视觉上下文组织方式：尽量保留对 GUI 操作有用的历史状态和 UI 元素，同时减少冗余截图和冗余视觉 token 的计算。

## 方法

项目实现了从 agent prompt 构造、backend 输入处理到 Qwen3-VL 本地模型前向的完整压缩链路。整体研究不是只调一个压缩开关，而是先把 GUI agent 的视觉上下文开销拆成几个可能的压缩位置，再分别实现、评测和组合。

<div class="project-table-scroll">
  <table class="project-compact-table project-method-table">
    <thead>
      <tr>
        <th>方向</th>
        <th>已实现方法</th>
        <th>研究重点</th>
      </tr>
    </thead>
    <tbody>
      <tr>
        <td>Token pruning</td>
        <td>random / FastV / Diff / DART / IPCV</td>
        <td>比较 token 重要性估计方式</td>
      </tr>
      <tr>
        <td>Multi-resolution history</td>
        <td>recent / oldest / random / attention / diff</td>
        <td>研究哪些历史帧值得高保真保留</td>
      </tr>
      <tr>
        <td>UI selection</td>
        <td>ShowUI-style skip / drop-LLM / drop-ViT</td>
        <td>用 UI component 冗余减少视觉 token</td>
      </tr>
      <tr>
        <td>Dynamic budget</td>
        <td>attention density / image complexity</td>
        <td>为不同截图动态分配 keep ratio</td>
      </tr>
      <tr>
        <td>组合策略</td>
        <td>MultiRes + UI drop-ViT / dynamic budget</td>
        <td>统一图像级与 token 级压缩</td>
      </tr>
    </tbody>
  </table>
</div>

其中，MultiRes 负责“哪几张历史图应该更清楚”，UI selection 负责“每张图内部哪些 UI 区域应该保留”。最终组合方法把这两个层次连接起来：当前截图保留更高预算，历史截图按分辨率和 saliency 分配不同 UI token keep ratio，从而避免简单叠加两个压缩方法导致当前帧 grounding 被过度破坏。

## 实验

评测以 OSWorld 的 361 个桌面任务为主，覆盖 Chrome、LibreOffice、GIMP、VS Code、多应用协同等 10 个 domain。考虑到 GUI agent 的运行结果方差较大，项目没有只看单次运行结果，而是对每个代表方法进行多次运行并汇总平均分、平均耗时和 stable success。

这里的 stable success 指任务在多次重复运行中均成功的比例，用来观察方法是否只是偶然跑分高，还是能稳定解决同一批 GUI 任务。

<div class="project-table-scroll">
  <table class="project-result-table">
    <thead>
      <tr>
        <th>代表方法</th>
        <th>Keep</th>
        <th>Score</th>
        <th>Stable</th>
        <th>Core / Step</th>
        <th>Rel.Score</th>
        <th>Speedup</th>
        <th>结论</th>
      </tr>
    </thead>
    <tbody>
      <tr>
        <td>Vanilla</td>
        <td>100%</td>
        <td>0.4468</td>
        <td>0.3380</td>
        <td>17.37s</td>
        <td>100.0%</td>
        <td>-</td>
        <td>baseline</td>
      </tr>
      <tr>
        <td>TokenPrune-DART</td>
        <td>80%</td>
        <td>0.4488</td>
        <td>0.3435</td>
        <td>16.68s</td>
        <td>100.4%</td>
        <td>3.9%</td>
        <td>accuracy-first</td>
      </tr>
      <tr>
        <td>MultiRes-Recent</td>
        <td>52.5%</td>
        <td>0.4373</td>
        <td>0.3463</td>
        <td>13.56s</td>
        <td>97.9%</td>
        <td>21.9%</td>
        <td>稳定提速</td>
      </tr>
      <tr>
        <td>UI Drop-ViT</td>
        <td>63%</td>
        <td>0.4428</td>
        <td>0.3324</td>
        <td>14.28s</td>
        <td>99.1%</td>
        <td>17.8%</td>
        <td>效果均衡</td>
      </tr>
      <tr>
        <td>MultiRes + UI dynamic budget</td>
        <td>38.85%</td>
        <td>0.4289</td>
        <td>0.3352</td>
        <td>12.18s</td>
        <td>96.0%</td>
        <td>29.9%</td>
        <td>最终组合</td>
      </tr>
    </tbody>
  </table>
</div>

从结果看，单独的 TokenPrune 更偏 accuracy-first，但速度收益有限；MultiRes 能稳定减少历史截图带来的上下文开销；UISelection Drop-ViT 说明 GUI 场景里的组件级冗余可以被直接转化为 ViT 和 LLM 两侧的计算节省。最终的 MultiRes + UISelection Dynamic Budget 不是简单叠加，而是按图像角色和历史 saliency 分配 token 预算，在保留约 96% baseline score 的同时实现约 30% 的 step-level core-time 加速。

## 工程实现

工程侧重点在于把不同压缩思路纳入同一套可复现实验闭环，而不是只做离线 token 数估计。项目将方法配置、任务调度、样本记录、耗时统计和多次运行汇总串成统一流程，使 TokenPrune、MultiRes、UISelection 及其组合方法能在相同任务集合和相近运行条件下比较。

这套流程也服务于结果分析：每个实验不仅记录平均分和平均耗时，还保留样本级成功/失败、步骤数、稳定成功任务集合和压缩统计。这样可以进一步区分“单次运行碰巧成功”的方法和在 GUI agent 高方差场景下更稳定的压缩策略。

## 状态

这是实习期间围绕 GUI Agent 推理压缩开展的研究性质项目，当前以本地实现、实验分析和项目经历形式整理。
