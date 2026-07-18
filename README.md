# Systems & Architecture Sandbox

A curated development sandbox containing implementations of low-level algorithms, mathematical modeling from scratch, and hardware computation modules. This repository houses standalone mini-projects focused on performance optimization, hardware-friendly data tracking, and signal processing.

## Repository Contents

| Directory | Domain / Core Architecture | Primary Technology |
| :--- | :--- | :--- |
| **`Fixed Point Multiplier and Divider`** | Custom Fixed Point Multiplication & Division unit | Verilog |
| **`FIR filter design`** | Pipelined Finite Impulse Response digital lowpass filter | Verilog |
| **`Huffman Encoding`** | Lossless data compression via bit-packed prefix streams | C++ |
| **`NN MNIST Classification`** | Fully connected neural network built from first principles | Python / NumPy |
| **`Eigenvalue Calculator`** | Low-level matrix algorithms and linear algebra calculations | C |

---
## Deep Dives

### 1. Fixed Point Multiplier and Divider (Verilog)
*   **Architecture:** Designed a parameterizable fixed-point divider using the Newton-Raphson root-finding method to achieve quadratic convergence, completely bypassing slow combinational long division.
*   **Optimizations:** Implemented a structural `LeadingZeroCounter` and `BarrelShifter` to normalize denominators into the $[0.5, 1.0)$ range. Seeds the initial guess via an internal LUT using Piecewise Constant Approximation to drop initial error.
*   **Verification:** Validated execution against a Python double-precision golden model using automated testbenches, achieving absolute convergence within 3 clock cycles with minimal fixed-point truncation error.

### 2. FIR Filter Design (Verilog)
*   **Architecture:** Implemented a linear-phase Symmetric Finite Impulse Response (FIR) digital filter. Exploited structural coefficient symmetry via pre-adder blocks to fold the delay line, reducing physical multiplier hardware by 50%.
*   **Optimizations:** Time-multiplexed a single hardware MAC (Multiply-Accumulate) unit driven by a synchronous tracking counter to stream coefficients out of an internal ROM, maximizing throughput while minimizing fabric area. 
*   **FPGA Deployment:** Fully balanced data paths using a 3-stage execution pipeline to maximize operating frequency ($F_{max}$) and prevent structural overflow. Successfully synthesized, timed, and deployed the design onto an Intel DE10-Nano FPGA board.

### 3. Huffman Encoding Engine (C++)
*   **Architecture:** Engineered an object-oriented compression pipeline utilizing a pointer-based binary tree structure and a min-heap to dynamically parse and evaluate character frequencies.
*   **Optimizations:** Built a high-performance `BitWriter` module that applies native bitwise shifts onto an integer accumulator, packing variable-length prefix paths into tight, byte-aligned memory streams to minimize disk overhead.
*   **Memory Management:** Implemented explicit deep-copy constructors and recursive class destructors to handle dynamic node management safely and ensure zero memory leaks during file parsing.

### 4. NN MNIST Classification from Scratch (Python)
*   **Architecture:** Developed a 3-layer fully connected deep neural network for handwritten digit recognition completely from first principles.
*   **Optimizations:** Bypassed high-level machine learning frameworks to implement forward propagation, cross-entropy loss tracking, and backpropagation gradients entirely inside highly vectorized, raw NumPy matrix operations.

### 5. Eigenvalue Calculator (C)
*   **Architecture:** Developed a high-precision matrix computation engine designed to compute the eigenvalues of real matrices without external runtime libraries.
*   **Algorithm Details:** Performs QR decomposition using Givens Rotations to reduce input matrices to upper Hessenberg structures, then deploys Rayleigh Quotient Iteration to get Jordan blocks to achieve higher convergence speed.
