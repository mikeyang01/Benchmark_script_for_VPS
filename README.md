# VPS Benchmark Tool Collection

English | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Español](README.es.md)

Test a VPS's specs, CPU, disk, network and GPU.

![Debian 10+](https://img.shields.io/badge/Debian-10%2B-A81D33?logo=debian&logoColor=white)
![Ubuntu 18.04+](https://img.shields.io/badge/Ubuntu-18.04%2B-E95420?logo=ubuntu&logoColor=white)
![Rocky Linux 8+](https://img.shields.io/badge/Rocky%20Linux-8%2B-10B981?logo=rockylinux&logoColor=white)
![AlmaLinux 8+](https://img.shields.io/badge/AlmaLinux-8%2B-0F4266?logo=almalinux&logoColor=white)

So far tested only on Debian 13 (x86_64).

- **Most people only need the [one-click benchmark](#one-click-benchmark-recommended)**: a single script, `bench.sh`, that covers the common tests.
- **For more detailed testing**, see the [individual tools](#individual-tools-optional). Each one works on its own, without `bench.sh`.

## One-click benchmark (recommended)

```bash
curl -fsSL -o bench.sh https://raw.githubusercontent.com/mikeyang01/Benchmark_script_for_VPS/master/bench.sh && bash bench.sh
```

Pick a test from the menu, or run one directly:

| Test | Command | What it does |
|---|---|---|
| Specs | `bash bench.sh spec` | CPU, memory, disk, virtualization, location: check them against the plan you ordered. A few seconds |
| Light | `bash bench.sh light` | System info, CPU, disk, network. 1–2 min, installs nothing |
| Full | `bash bench.sh full` | Geekbench 5, stress-ng, fio, network, GPU. 10–20 min |
| Network | `bash bench.sh network` | Latency, upload, and download from 5 regions. Up to ~700 MB of traffic |
| CPU | `bash bench.sh cpu` | OpenSSL speed + Geekbench 5 |
| GPU | `bash bench.sh gpu` | GPU detection + clpeak (OpenCL). Skipped if there is no GPU |

`full` and `gpu` may install packages; add `--no-install` to prevent that. Geekbench publishes its result to a public page; add `--no-upload` to skip it.

## Individual tools (optional)

If you have run the one-click benchmark, you can skip the tools marked "Included" unless you want to change their settings.

| Tool | Purpose | In the one-click benchmark? |
|---|---|---|
| [Geekbench 5](#geekbench-5) | CPU score | Included (`cpu`, `full`) |
| [stress-ng](#stress-ng) | CPU, memory and I/O stress test | Partly (`full` stresses the CPU only) |
| [fio](#fio) | Disk I/O test | Included (`full`) |
| [speedtest-cli](#speedtest-cli) | Speed to the nearest Speedtest server | No, `network` uses other servers |
| [Ookla Speedtest CLI](#ookla-speedtest-cli) | Official Speedtest command-line tool | No |
| [BestTrace](#besttrace) | Show the network route | No |
| [SuperBench](#superbench), [YABS](#yabs) | Other all-in-one scripts | No, these are alternatives |
| [Web GPU test](#web-gpu-test) | Test a desktop graphics card | No, runs in a browser |

### Geekbench 5

Downloads and runs Geekbench 5 in about 1–5 minutes and publishes the result to a public page. Tests single-core and multi-core performance: AES-XTS, Text Compression, Image Compression, Navigation, HTML5, SQLite, PDF Rendering, Text Rendering, Machine Learning.

```bash
curl -L -o gk5.sh https://raw.githubusercontent.com/mikeyang01/Benchmark_script_for_VPS/master/geekbench5.sh && bash gk5.sh
```

<img src="https://raw.githubusercontent.com/mikeyang01/Benchmark_script_for_VPS/master/gb5-sample.jpg" width="300">

### speedtest-cli

Picks the server with the lowest latency, then tests download and upload speed. From [sivel/speedtest-cli](https://github.com/sivel/speedtest-cli); needs Python 3.

```bash
curl -L https://raw.githubusercontent.com/sivel/speedtest-cli/master/speedtest.py | python3 -
```

### Ookla Speedtest CLI

The official Speedtest tool, with upload, download and latency stats. Run `speedtest` after installing.

```bash
sudo apt-get install curl
curl -s https://packagecloud.io/install/repositories/ookla/speedtest-cli/script.deb.sh | sudo bash
sudo apt-get install speedtest
```

### stress-ng

Configurable stress types and duration for stability testing.

```bash
sudo apt install -y stress-ng
stress-ng --cpu 4 --io 2 --vm 2 --timeout 60s
```

### fio

Supports read/write modes, I/O depth, concurrency and more.

```bash
sudo apt install -y fio
fio --name=test --size=1G --filename=testfile --bs=4k --rw=randrw --ioengine=libaio --iodepth=64 --runtime=60 --numjobs=4 --group_reporting
```

### BestTrace

Visual traceroute with IP geolocation, useful for analyzing international routes.

```bash
wget https://cdn.ipip.net/17mon/besttrace4linux.zip
unzip besttrace4linux.zip
chmod +x besttrace
./besttrace -q 1 <ip-address>
```

### SuperBench

Optimized for China: tests speed to mainland China, disk I/O and basic performance.

```bash
bash <(curl -Lso- https://git.io/superbench)
```

### YABS

Minimalist script that quickly tests disk I/O, Geekbench scores and network bandwidth.

```bash
curl -sL yabs.sh | bash
```

### Web GPU test

WebGL-based, nothing to install. Open in a browser: [https://cznull.github.io/vsbm](https://cznull.github.io/vsbm)

<img src="https://raw.githubusercontent.com/mikeyang01/Benchmark_script_for_VPS/master/gpu_stress_test.jpeg" width="300">
