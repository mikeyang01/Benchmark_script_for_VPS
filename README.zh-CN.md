# VPS 基准测试工具集合

[English](README.md) | 简体中文 | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Español](README.es.md)

测试 VPS 的配置、CPU、磁盘、网络和 GPU。

![Debian 10+](https://img.shields.io/badge/Debian-10%2B-A81D33?logo=debian&logoColor=white)
![Ubuntu 18.04+](https://img.shields.io/badge/Ubuntu-18.04%2B-E95420?logo=ubuntu&logoColor=white)
![Rocky Linux 8+](https://img.shields.io/badge/Rocky%20Linux-8%2B-10B981?logo=rockylinux&logoColor=white)
![AlmaLinux 8+](https://img.shields.io/badge/AlmaLinux-8%2B-0F4266?logo=almalinux&logoColor=white)

目前只在 Debian 13（x86_64）上实测过。

- **大多数人只需要[一键测试](#一键测试推荐)**：一个脚本 `bench.sh`，覆盖常用测试。
- **需要更细的测试时**，再看[单项工具](#单项工具可选)：它们各自独立，不依赖 `bench.sh`。

## 一键测试（推荐）

```bash
curl -fsSL -o bench.sh https://raw.githubusercontent.com/mikeyang01/Benchmark_script_for_VPS/master/bench.sh && bash bench.sh
```

运行后在菜单中选择，也可以直接指定测试项：

| 测试 | 命令 | 内容 |
|---|---|---|
| 配置核对 | `bash bench.sh spec` | CPU、内存、磁盘、虚拟化、机房位置，用来和购买的套餐对比，几秒完成 |
| 轻度测试 | `bash bench.sh light` | 系统信息、CPU、磁盘、网络，约 1~2 分钟，不安装任何软件 |
| 完整测试 | `bash bench.sh full` | Geekbench 5、stress-ng、fio、网络、GPU，约 10~20 分钟 |
| 网络测试 | `bash bench.sh network` | 延迟、上传，以及 5 个地区的下载速度，最多消耗约 700 MB 流量 |
| CPU 测试 | `bash bench.sh cpu` | OpenSSL 测速 + Geekbench 5 |
| GPU 测试 | `bash bench.sh gpu` | 检测 GPU 并运行 clpeak（OpenCL），没有 GPU 时自动跳过 |

`full` 和 `gpu` 可能会安装软件包，加 `--no-install` 可禁止安装。Geekbench 会把结果发布到公开网页，加 `--no-upload` 可跳过。

## 单项工具（可选）

已经跑过一键测试的话，标有“已包含”的工具不用再跑，除非你想自己调整参数。

| 工具 | 用途 | 一键测试是否包含 |
|---|---|---|
| [Geekbench 5](#geekbench-5) | CPU 跑分 | 已包含（`cpu`、`full`） |
| [stress-ng](#stress-ng) | CPU、内存、I/O 压力测试 | 部分包含（`full` 只压 CPU） |
| [fio](#fio) | 磁盘 I/O 测试 | 已包含（`full`） |
| [speedtest-cli](#speedtest-cli) | 测到最近的 Speedtest 节点的网速 | 不包含，`network` 用的是其他节点 |
| [Ookla Speedtest CLI](#ookla-speedtest-cli) | Speedtest 官方命令行工具 | 不包含 |
| [BestTrace](#besttrace) | 查看网络路由 | 不包含 |
| [SuperBench](#superbench)、[YABS](#yabs) | 其他综合测试脚本 | 不包含，可作为替代 |
| [GPU 网页测试](#gpu-网页测试) | 测试桌面电脑的显卡 | 不包含，在浏览器中运行 |

### Geekbench 5

自动下载并运行 Geekbench 5，约 1~5 分钟，结果会发布到公开网页。测试单核与多核性能，包括 AES-XTS、文本压缩、图像压缩、导航、HTML5、SQLite、PDF 渲染、文本渲染、机器学习。

```bash
curl -L -o gk5.sh https://raw.githubusercontent.com/mikeyang01/Benchmark_script_for_VPS/master/geekbench5.sh && bash gk5.sh
```

<img src="https://raw.githubusercontent.com/mikeyang01/Benchmark_script_for_VPS/master/gb5-sample.jpg" width="300">

### speedtest-cli

自动选择延迟最低的节点，测试下载和上传速度。来自 [sivel/speedtest-cli](https://github.com/sivel/speedtest-cli)，需要 Python 3。

```bash
curl -L https://raw.githubusercontent.com/sivel/speedtest-cli/master/speedtest.py | python3 -
```

### Ookla Speedtest CLI

Speedtest 官方命令行工具，提供上传、下载与延迟统计。安装后运行 `speedtest`。

```bash
sudo apt-get install curl
curl -s https://packagecloud.io/install/repositories/ookla/speedtest-cli/script.deb.sh | sudo bash
sudo apt-get install speedtest
```

### stress-ng

可配置压测类型与持续时间，用于稳定性测试。

```bash
sudo apt install -y stress-ng
stress-ng --cpu 4 --io 2 --vm 2 --timeout 60s
```

### fio

支持读写模式、I/O 深度、并发数等高级参数。

```bash
sudo apt install -y fio
fio --name=test --size=1G --filename=testfile --bs=4k --rw=randrw --ioengine=libaio --iodepth=64 --runtime=60 --numjobs=4 --group_reporting
```

### BestTrace

可视化 traceroute 工具，支持 IP 地理定位，适合分析国际路由路径。

```bash
wget https://cdn.ipip.net/17mon/besttrace4linux.zip
unzip besttrace4linux.zip
chmod +x besttrace
./besttrace -q 1 <ip-address>
```

### SuperBench

面向中国网络优化，适合测试中国大陆方向测速、磁盘 I/O 与基础性能。

```bash
bash <(curl -Lso- https://git.io/superbench)
```

### YABS

极简风格，可快速测试磁盘 I/O、Geekbench 分数与网络带宽。

```bash
curl -sL yabs.sh | bash
```

### GPU 网页测试

基于 WebGL，无需安装，在浏览器中打开：[https://cznull.github.io/vsbm](https://cznull.github.io/vsbm)

<img src="https://raw.githubusercontent.com/mikeyang01/Benchmark_script_for_VPS/master/gpu_stress_test.jpeg" width="300">
