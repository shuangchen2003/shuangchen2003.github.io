---
title: "Innovator-VL：科学发现多模态大模型"
subtitle: "大规模多模态训练数据预处理与 CPT/SFT 模型训练实践"
period: "2025.11 - 2026.02"
role: "大规模数据预处理与模型训练"
status: "arXiv 技术报告 / 代码、模型与数据开源"
sort_order: 2
tags:
  - "Scientific MLLM"
  - "CPT / SFT"
  - "Data Preprocessing"
  - "Model Training"
  - "Multimodal Reasoning"
summary: "Innovator-VL 面向科学场景中的多模态理解与推理。项目工作侧重于大规模多模态训练数据预处理、持续预训练（CPT）与监督微调（SFT）训练执行：将通用与科学样本组织成可训练的数据流，支撑 8B 级 MLLM 的训练迭代，并在通用视觉、数学推理与科学基准上验证模型能力。"
problem: "科学 MLLM 训练不只需要领域数据，还需要把异构图文样本、科学问答与通用多模态数据稳定地转成可扩展训练输入；当数据量和训练阶段放大后，格式一致性、样本混合、训练稳定性和实验可追踪性都会直接影响模型效果。"
approach: "Innovator-VL 的训练侧工作覆盖大规模训练数据预处理、训练样本组织，以及 CPT/SFT 阶段的模型训练与实验迭代；整体模型以 Qwen2.5-VL 为基础，结合通用多模态数据与科学任务数据训练 Instruct 与 Thinking 两类模型。"
impact: "项目沉淀了从训练数据准备、训练任务执行到 benchmark 反馈分析的完整 MLLM 训练流程经验；技术报告展示 Innovator-VL-8B 在通用、多模态推理和科学 benchmark 上具备竞争力。"
links:
  - label: "Paper"
    url: "https://arxiv.org/abs/2601.19325"
  - label: "Project"
    url: "https://innovatorlm.github.io/Innovator-VL"
  - label: "Code"
    url: "https://github.com/InnovatorLM/Innovator-VL"
  - label: "机器之心"
    url: "https://mp.weixin.qq.com/s/_SuNLvgNsoOA8HWrvwRGsw"
  # - label: "Instruct Model"
  #   url: "https://huggingface.co/InnovatorLab/Innovator-VL-8B-Instruct"
  # - label: "Thinking Model"
  #   url: "https://huggingface.co/InnovatorLab/Innovator-VL-8B-Thinking"
---

## 背景

科学发现中的多模态任务往往同时要求模型理解图像、图表、化学结构、反应式、显微图像和自然语言问题。相比通用视觉问答，这类场景更依赖领域符号、细粒度视觉线索和长链推理；而在真实训练流程中，模型效果不仅取决于是否有数据，也取决于这些数据能否被稳定、可追踪地组织进大规模 CPT/SFT 训练。

Innovator-VL 的公开技术报告展示了一条透明可复现的科学 MLLM 训练路线。项目实践重点放在大规模多模态训练数据预处理和模型训练迭代：把不同来源、不同任务形态的样本转成训练系统可以消费的数据流，并在 CPT/SFT 过程中观察数据混合、训练设置与评测结果之间的关系。

## 方法

Innovator-VL 将科学 MLLM 的构建拆成一条端到端可复现的训练流程，覆盖数据处理、持续预训练、监督微调、强化学习和评测。这里重点呈现训练侧工程实践：在数据进入大规模训练前完成格式、图文输入、任务模板和训练配置的组织，使 CPT/SFT 实验能够稳定运行并形成可追踪的评测反馈。

<figure class="paper-figure paper-figure-wide">
  <img src="/assets/img/projects/innovator/architecture.png" alt="Innovator-VL 整体框架：科学多模态数据、透明训练流程、Instruct 与 Thinking 模型及评测任务">
  <figcaption>Figure 1. Innovator-VL 整体框架：围绕科学多模态训练数据、CPT/SFT、强化学习与综合评测，形成面向科学发现的 MLLM 训练流程。</figcaption>
</figure>

- **Large-scale preprocessing**：将通用多模态样本与科学任务样本整理为可训练输入，处理图文路径、任务模板、样本字段、数据混合和训练阶段划分等工程细节。
- **CPT / SFT training practice**：训练实践覆盖 8B 级 MLLM 的持续预训练与监督微调实验，关注训练任务配置、数据配比、训练稳定性和评测反馈。
- **General + scientific alignment**：将通用多模态能力与科学任务能力放在同一训练框架中优化，避免模型获得科学专长时牺牲基础视觉、OCR、文档理解和真实场景推理能力。
- **Instruct and Thinking models**：Instruct 模型面向直接的科学多模态理解与问答；Thinking 模型进一步通过强化学习增强长程推理和数学/科学问题求解。

## 实验

技术报告在通用视觉、多模态推理和科学任务三类 benchmark 上评估 Innovator-VL。项目主页将结果分为 general、math & reasoning 与 science 三组：Instruct 模型在通用多模态 benchmark 上保持同尺寸开源模型中的竞争力；Thinking 模型在视觉数学与推理任务上进一步提升；科学任务则覆盖化学、反应理解、分子解析、显微分析和科学 VQA 等场景。

<figure class="paper-figure paper-figure-full">
  <img src="/assets/img/projects/innovator/performance.png" alt="Innovator-VL 在通用、多模态推理和科学 benchmark 上与同尺寸模型的性能对比">
  <figcaption>Figure 2. Innovator-VL 性能概览：在通用视觉、数学推理和科学任务上展示 Instruct 与 Thinking 模型的综合表现。</figcaption>
</figure>

一个值得强调的结果是数据效率：论文报告 Innovator-VL 使用少于五百万条科学训练样本，仍能在多个科学与通用多模态任务上取得有竞争力的表现。对模型训练实践而言，这说明数据预处理质量、样本混合方式和 CPT/SFT 阶段设置，可能和数据规模本身一样影响最终模型能力。

## 开源与状态

当前公开版本为 arXiv 技术报告，项目主页同步提供 Paper、Code、模型权重与数据资源入口。代码仓库已公开，中文介绍可参考机器之心推文。
