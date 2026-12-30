# VPS ベンチマークツール集

[English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | 日本語 | [한국어](README.ko.md) | [Español](README.es.md)

VPS のスペック、CPU、ディスク、ネットワーク、GPU をテストします。

![Debian 10+](https://img.shields.io/badge/Debian-10%2B-A81D33?logo=debian&logoColor=white)
![Ubuntu 18.04+](https://img.shields.io/badge/Ubuntu-18.04%2B-E95420?logo=ubuntu&logoColor=white)
![Rocky Linux 8+](https://img.shields.io/badge/Rocky%20Linux-8%2B-10B981?logo=rockylinux&logoColor=white)
![AlmaLinux 8+](https://img.shields.io/badge/AlmaLinux-8%2B-0F4266?logo=almalinux&logoColor=white)

動作確認済みの環境は、現在 Debian 13（x86_64）のみです。

- **ほとんどの場合は[ワンクリックテスト](#ワンクリックテスト推奨)だけで十分です**：スクリプト `bench.sh` ひとつで主なテストを実行できます。
- **より詳しくテストしたい場合**は、[個別ツール](#個別ツール任意)をご覧ください。それぞれ独立しており、`bench.sh` は不要です。

## ワンクリックテスト（推奨）

```bash
curl -fsSL -o bench.sh https://raw.githubusercontent.com/mikeyang01/Benchmark_script_for_VPS/master/bench.sh && bash bench.sh
```

メニューからテストを選ぶか、直接指定して実行します：

| テスト | コマンド | 内容 |
|---|---|---|
| スペック確認 | `bash bench.sh spec` | CPU、メモリ、ディスク、仮想化、ロケーションを表示。契約したプランと照合できます。数秒で完了 |
| 簡易テスト | `bash bench.sh light` | システム情報、CPU、ディスク、ネットワーク。1～2 分、インストール不要 |
| フルテスト | `bash bench.sh full` | Geekbench 5、stress-ng、fio、ネットワーク、GPU。10～20 分 |
| ネットワーク | `bash bench.sh network` | 遅延、アップロード、5 地域からのダウンロード速度。通信量は最大約 700 MB |
| CPU | `bash bench.sh cpu` | OpenSSL の速度測定 + Geekbench 5 |
| GPU | `bash bench.sh gpu` | GPU の検出と clpeak（OpenCL）。GPU がない場合はスキップ |

`full` と `gpu` はパッケージをインストールすることがあります。`--no-install` を付けるとインストールしません。Geekbench は結果を公開ページに掲載します。`--no-upload` を付けるとスキップします。

## 個別ツール（任意）

ワンクリックテストを実行済みなら、設定を変えて試したい場合を除き、「含む」と書かれたツールを実行する必要はありません。

| ツール | 用途 | ワンクリックテストに含まれるか |
|---|---|---|
| [Geekbench 5](#geekbench-5) | CPU スコア | 含む（`cpu`、`full`） |
| [stress-ng](#stress-ng) | CPU、メモリ、I/O の負荷テスト | 一部含む（`full` は CPU のみ） |
| [fio](#fio) | ディスク I/O テスト | 含む（`full`） |
| [speedtest-cli](#speedtest-cli) | 最寄りの Speedtest サーバーとの通信速度 | 含まない（`network` は別のサーバーを使用） |
| [Ookla Speedtest CLI](#ookla-speedtest-cli) | Speedtest 公式コマンドラインツール | 含まない |
| [BestTrace](#besttrace) | ネットワーク経路の表示 | 含まない |
| [SuperBench](#superbench), [YABS](#yabs) | その他の総合テストスクリプト | 含まない（代替ツール） |
| [GPU ウェブテスト](#gpu-ウェブテスト) | デスクトップ PC のグラフィックカードのテスト | 含まない（ブラウザで実行） |

### Geekbench 5

Geekbench 5 をダウンロードして実行します。所要時間は約 1～5 分で、結果は公開ページに掲載されます。シングルコアとマルチコアの性能を測定します：AES-XTS、テキスト圧縮、画像圧縮、ナビゲーション、HTML5、SQLite、PDF レンダリング、テキストレンダリング、機械学習。

```bash
curl -L -o gk5.sh https://raw.githubusercontent.com/mikeyang01/Benchmark_script_for_VPS/master/geekbench5.sh && bash gk5.sh
```

<img src="https://raw.githubusercontent.com/mikeyang01/Benchmark_script_for_VPS/master/gb5-sample.jpg" width="300">

### speedtest-cli

遅延が最も小さいサーバーを自動で選び、ダウンロードとアップロードの速度を測定します。[sivel/speedtest-cli](https://github.com/sivel/speedtest-cli) のスクリプトで、Python 3 が必要です。

```bash
curl -L https://raw.githubusercontent.com/sivel/speedtest-cli/master/speedtest.py | python3 -
```

### Ookla Speedtest CLI

Speedtest の公式ツールです。アップロード、ダウンロード、遅延を測定します。インストール後に `speedtest` を実行してください。

```bash
sudo apt-get install curl
curl -s https://packagecloud.io/install/repositories/ookla/speedtest-cli/script.deb.sh | sudo bash
sudo apt-get install speedtest
```

### stress-ng

負荷の種類と時間を設定でき、安定性テストに使えます。

```bash
sudo apt install -y stress-ng
stress-ng --cpu 4 --io 2 --vm 2 --timeout 60s
```

### fio

読み書きモード、I/O 深度、並列数などを細かく設定できます。

```bash
sudo apt install -y fio
fio --name=test --size=1G --filename=testfile --bs=4k --rw=randrw --ioengine=libaio --iodepth=64 --runtime=60 --numjobs=4 --group_reporting
```

### BestTrace

IP の位置情報に対応した traceroute ツールです。国際経路の分析に便利です。

```bash
wget https://cdn.ipip.net/17mon/besttrace4linux.zip
unzip besttrace4linux.zip
chmod +x besttrace
./besttrace -q 1 <ip-address>
```

### SuperBench

中国のネットワーク向けに最適化されています。中国本土への速度、ディスク I/O、基本性能をテストします。

```bash
bash <(curl -Lso- https://git.io/superbench)
```

### YABS

ディスク I/O、Geekbench スコア、ネットワーク帯域を手早くテストするシンプルなスクリプトです。

```bash
curl -sL yabs.sh | bash
```

### GPU ウェブテスト

WebGL ベースで、インストールは不要です。ブラウザで開いてください：[https://cznull.github.io/vsbm](https://cznull.github.io/vsbm)

<img src="https://raw.githubusercontent.com/mikeyang01/Benchmark_script_for_VPS/master/gpu_stress_test.jpeg" width="300">
