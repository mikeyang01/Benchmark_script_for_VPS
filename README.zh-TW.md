# VPS 基準測試工具集

[English](README.md) | [简体中文](README.zh-CN.md) | 繁體中文 | [日本語](README.ja.md) | [한국어](README.ko.md) | [Español](README.es.md)

測試 VPS 的規格、CPU、磁碟、網路和 GPU。

![Debian 10+](https://img.shields.io/badge/Debian-10%2B-A81D33?logo=debian&logoColor=white)
![Ubuntu 18.04+](https://img.shields.io/badge/Ubuntu-18.04%2B-E95420?logo=ubuntu&logoColor=white)
![Rocky Linux 8+](https://img.shields.io/badge/Rocky%20Linux-8%2B-10B981?logo=rockylinux&logoColor=white)
![AlmaLinux 8+](https://img.shields.io/badge/AlmaLinux-8%2B-0F4266?logo=almalinux&logoColor=white)

目前只在 Debian 13（x86_64）上實測過。

- **大多數人只需要[一鍵測試](#一鍵測試推薦)**：一個腳本 `bench.sh`，涵蓋常用測試。
- **需要更細的測試時**，再看[單項工具](#單項工具可選)：它們各自獨立，不依賴 `bench.sh`。

## 一鍵測試（推薦）

```bash
curl -fsSL -o bench.sh https://raw.githubusercontent.com/mikeyang01/Benchmark_script_for_VPS/master/bench.sh && bash bench.sh
```

執行後在選單中選擇，也可以直接指定測試項目：

| 測試 | 指令 | 內容 |
|---|---|---|
| 規格核對 | `bash bench.sh spec` | CPU、記憶體、磁碟、虛擬化、機房位置，用來和購買的方案比對，幾秒完成 |
| 輕度測試 | `bash bench.sh light` | 系統資訊、CPU、磁碟、網路，約 1~2 分鐘，不安裝任何軟體 |
| 完整測試 | `bash bench.sh full` | Geekbench 5、stress-ng、fio、網路、GPU，約 10~20 分鐘 |
| 網路測試 | `bash bench.sh network` | 延遲、上傳，以及 5 個地區的下載速度，最多消耗約 700 MB 流量 |
| CPU 測試 | `bash bench.sh cpu` | OpenSSL 測速 + Geekbench 5 |
| GPU 測試 | `bash bench.sh gpu` | 偵測 GPU 並執行 clpeak（OpenCL），沒有 GPU 時自動略過 |

`full` 和 `gpu` 可能會安裝套件，加上 `--no-install` 可禁止安裝。Geekbench 會把結果發布到公開網頁，加上 `--no-upload` 可略過。

## 單項工具（可選）

如果已經跑過一鍵測試，標有「已包含」的工具不用再跑，除非你想自己調整參數。

| 工具 | 用途 | 一鍵測試是否包含 |
|---|---|---|
| [Geekbench 5](#geekbench-5) | CPU 跑分 | 已包含（`cpu`、`full`） |
| [stress-ng](#stress-ng) | CPU、記憶體、I/O 壓力測試 | 部分包含（`full` 只壓 CPU） |
| [fio](#fio) | 磁碟 I/O 測試 | 已包含（`full`） |
| [speedtest-cli](#speedtest-cli) | 到最近的 Speedtest 節點的網速 | 不包含，`network` 使用其他節點 |
| [Ookla Speedtest CLI](#ookla-speedtest-cli) | Speedtest 官方命令列工具 | 不包含 |
| [BestTrace](#besttrace) | 查看網路路由 | 不包含 |
| [SuperBench](#superbench), [YABS](#yabs) | 其他綜合測試腳本 | 不包含，可作為替代 |
| [GPU 網頁測試](#gpu-網頁測試) | 測試桌上型電腦的顯示卡 | 不包含，在瀏覽器中執行 |

### Geekbench 5

自動下載並執行 Geekbench 5，約 1~5 分鐘，結果會發布到公開網頁。測試單核與多核效能：AES-XTS、文字壓縮、影像壓縮、導航、HTML5、SQLite、PDF 算繪、文字算繪、機器學習。

```bash
curl -L -o gk5.sh https://raw.githubusercontent.com/mikeyang01/Benchmark_script_for_VPS/master/geekbench5.sh && bash gk5.sh
```

<img src="https://raw.githubusercontent.com/mikeyang01/Benchmark_script_for_VPS/master/gb5-sample.jpg" width="300">

### speedtest-cli

自動選擇延遲最低的節點，測試下載和上傳速度。來自 [sivel/speedtest-cli](https://github.com/sivel/speedtest-cli)，需要 Python 3。

```bash
curl -L https://raw.githubusercontent.com/sivel/speedtest-cli/master/speedtest.py | python3 -
```

### Ookla Speedtest CLI

Speedtest 官方工具，提供上傳、下載與延遲統計。安裝後執行 `speedtest`。

```bash
sudo apt-get install curl
curl -s https://packagecloud.io/install/repositories/ookla/speedtest-cli/script.deb.sh | sudo bash
sudo apt-get install speedtest
```

### stress-ng

可設定壓力測試的類型與持續時間，用於穩定性測試。

```bash
sudo apt install -y stress-ng
stress-ng --cpu 4 --io 2 --vm 2 --timeout 60s
```

### fio

支援讀寫模式、I/O 深度、並行數等進階參數。

```bash
sudo apt install -y fio
fio --name=test --size=1G --filename=testfile --bs=4k --rw=randrw --ioengine=libaio --iodepth=64 --runtime=60 --numjobs=4 --group_reporting
```

### BestTrace

視覺化 traceroute 工具，支援 IP 地理定位，適合分析國際路由。

```bash
wget https://cdn.ipip.net/17mon/besttrace4linux.zip
unzip besttrace4linux.zip
chmod +x besttrace
./besttrace -q 1 <ip-address>
```

### SuperBench

針對中國網路最佳化，測試到中國大陸的速度、磁碟 I/O 與基本效能。

```bash
bash <(curl -Lso- https://git.io/superbench)
```

### YABS

極簡風格，可快速測試磁碟 I/O、Geekbench 分數與網路頻寬。

```bash
curl -sL yabs.sh | bash
```

### GPU 網頁測試

以 WebGL 為基礎，無需安裝，在瀏覽器中開啟：[https://cznull.github.io/vsbm](https://cznull.github.io/vsbm)

<img src="https://raw.githubusercontent.com/mikeyang01/Benchmark_script_for_VPS/master/gpu_stress_test.jpeg" width="300">
