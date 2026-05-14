# Advanced Arithmetic Logic and Shift Unit (ALSU)

A highly parameterizable and robust Arithmetic Logic and Shift Unit (ALSU) designed in Verilog, featuring a self-checking testbench for comprehensive functional verification.

---

## 📌 Project Overview
The **ALSU** is a core computational block designed to perform a wide array of operations, including arithmetic, bitwise logic, and multi-directional shifts/rotations. This project focuses on creating a **generic and reusable hardware module** that can be easily integrated into larger processor designs, with a strong emphasis on priority handling and error management.

---

## 🛠️ Design Features

### 1. Parameterizable RTL Design
* **Flexible Data Width:** Designed using Verilog parameters to support various data bit-widths without changing the core logic.
* **Comprehensive Operation Set:**
    * **Arithmetic:** Addition and Multiplication.
    * **Bitwise Logic:** AND, OR, XOR, etc.
    * **Shift/Rotate:** Multi-directional logical/arithmetic shifts and rotations.
* **Advanced Control Logic:** * **Priority Handling:** Implemented logic to manage prioritized operations.
    * **Input Bypassing:** Built-in features for efficient data path management.
    * **Error Detection:** Handles invalid opcodes and edge-case scenarios gracefully.

### 2. Robust Verification Environment
The design is backed by a self-checking testbench designed to ensure 100% accuracy:
* **Randomized Stimulus:** Uses randomized inputs to explore a vast state space and catch hidden bugs.
* **Self-Checking Mechanism:** Automatically compares the RTL output against an expected golden model.
* **Corner-Case Testing:** Specifically targets edge cases like maximum/minimum values, invalid opcodes, and reset sequences.
* **Full Coverage:** Validated all functional features including input bypassing and priority logic.

---

## 🏗️ Project Structure
```text
├── RTL/
│   └── ALSU.v             # Parameterizable ALSU Design
├── Verification/
│   └── ALSU_tb.v          # Robust Self-Checking Testbench
└── Scripts/
    └── compile_sim.do     # Automation script for Questa Sim