# VPS 벤치마크 도구 모음

[English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md) | 한국어 | [Español](README.es.md)

VPS의 사양, CPU, 디스크, 네트워크, GPU를 테스트합니다.

![Debian 10+](https://img.shields.io/badge/Debian-10%2B-A81D33?logo=debian&logoColor=white)
![Ubuntu 18.04+](https://img.shields.io/badge/Ubuntu-18.04%2B-E95420?logo=ubuntu&logoColor=white)
![Rocky Linux 8+](https://img.shields.io/badge/Rocky%20Linux-8%2B-10B981?logo=rockylinux&logoColor=white)
![AlmaLinux 8+](https://img.shields.io/badge/AlmaLinux-8%2B-0F4266?logo=almalinux&logoColor=white)

현재 Debian 13 (x86_64)에서만 실제로 테스트했습니다.

- **대부분은 [원클릭 테스트](#원클릭-테스트-권장)만으로 충분합니다**: 스크립트 `bench.sh` 하나로 주요 테스트를 실행합니다.
- **더 자세한 테스트가 필요하면** [개별 도구](#개별-도구-선택)를 참고하세요. 각각 독립적으로 동작하며 `bench.sh`가 필요 없습니다.

## 원클릭 테스트 (권장)

```bash
curl -fsSL -o bench.sh https://raw.githubusercontent.com/mikeyang01/Benchmark_script_for_VPS/master/bench.sh && bash bench.sh
```

메뉴에서 테스트를 고르거나 직접 지정해 실행합니다:

| 테스트 | 명령어 | 내용 |
|---|---|---|
| 사양 확인 | `bash bench.sh spec` | CPU, 메모리, 디스크, 가상화, 위치. 구매한 요금제와 비교할 수 있으며 몇 초면 끝납니다 |
| 간단 테스트 | `bash bench.sh light` | 시스템 정보, CPU, 디스크, 네트워크. 1~2분, 아무것도 설치하지 않음 |
| 전체 테스트 | `bash bench.sh full` | Geekbench 5, stress-ng, fio, 네트워크, GPU. 10~20분 |
| 네트워크 | `bash bench.sh network` | 지연 시간, 업로드, 5개 지역의 다운로드 속도. 트래픽 최대 약 700 MB |
| CPU | `bash bench.sh cpu` | OpenSSL 속도 측정 + Geekbench 5 |
| GPU | `bash bench.sh gpu` | GPU 감지 후 clpeak(OpenCL) 실행. GPU가 없으면 건너뜀 |

`full`과 `gpu`는 패키지를 설치할 수 있습니다. `--no-install`을 붙이면 설치하지 않습니다. Geekbench는 결과를 공개 페이지에 게시합니다. `--no-upload`를 붙이면 건너뜁니다.

## 개별 도구 (선택)

원클릭 테스트를 이미 실행했다면, 설정을 바꾸고 싶은 경우가 아닌 한 "포함"으로 표시된 도구는 실행하지 않아도 됩니다.

| 도구 | 용도 | 원클릭 테스트 포함 여부 |
|---|---|---|
| [Geekbench 5](#geekbench-5) | CPU 점수 | 포함 (`cpu`, `full`) |
| [stress-ng](#stress-ng) | CPU, 메모리, I/O 부하 테스트 | 일부 포함 (`full`은 CPU만) |
| [fio](#fio) | 디스크 I/O 테스트 | 포함 (`full`) |
| [speedtest-cli](#speedtest-cli) | 가장 가까운 Speedtest 서버와의 속도 | 미포함, `network`는 다른 서버를 사용 |
| [Ookla Speedtest CLI](#ookla-speedtest-cli) | Speedtest 공식 명령줄 도구 | 미포함 |
| [BestTrace](#besttrace) | 네트워크 경로 확인 | 미포함 |
| [SuperBench](#superbench), [YABS](#yabs) | 다른 종합 테스트 스크립트 | 미포함, 대체 도구 |
| [GPU 웹 테스트](#gpu-웹-테스트) | 데스크톱 그래픽 카드 테스트 | 미포함, 브라우저에서 실행 |

### Geekbench 5

Geekbench 5를 내려받아 실행합니다. 약 1~5분이 걸리며 결과는 공개 페이지에 게시됩니다. 싱글 코어와 멀티 코어 성능을 측정합니다: AES-XTS, 텍스트 압축, 이미지 압축, 내비게이션, HTML5, SQLite, PDF 렌더링, 텍스트 렌더링, 머신 러닝.

```bash
curl -L -o gk5.sh https://raw.githubusercontent.com/mikeyang01/Benchmark_script_for_VPS/master/geekbench5.sh && bash gk5.sh
```

<img src="https://raw.githubusercontent.com/mikeyang01/Benchmark_script_for_VPS/master/gb5-sample.jpg" width="300">

### speedtest-cli

지연 시간이 가장 짧은 서버를 자동으로 골라 다운로드와 업로드 속도를 측정합니다. 출처는 [sivel/speedtest-cli](https://github.com/sivel/speedtest-cli)이며 Python 3가 필요합니다.

```bash
curl -L https://raw.githubusercontent.com/sivel/speedtest-cli/master/speedtest.py | python3 -
```

### Ookla Speedtest CLI

업로드, 다운로드, 지연 시간을 측정하는 Speedtest 공식 도구입니다. 설치 후 `speedtest`를 실행하세요.

```bash
sudo apt-get install curl
curl -s https://packagecloud.io/install/repositories/ookla/speedtest-cli/script.deb.sh | sudo bash
sudo apt-get install speedtest
```

### stress-ng

부하 유형과 시간을 설정할 수 있어 안정성 테스트에 적합합니다.

```bash
sudo apt install -y stress-ng
stress-ng --cpu 4 --io 2 --vm 2 --timeout 60s
```

### fio

읽기/쓰기 모드, I/O 깊이, 동시 작업 수 등을 설정할 수 있습니다.

```bash
sudo apt install -y fio
fio --name=test --size=1G --filename=testfile --bs=4k --rw=randrw --ioengine=libaio --iodepth=64 --runtime=60 --numjobs=4 --group_reporting
```

### BestTrace

IP 위치 정보를 지원하는 traceroute 도구로, 국제 경로 분석에 유용합니다.

```bash
wget https://cdn.ipip.net/17mon/besttrace4linux.zip
unzip besttrace4linux.zip
chmod +x besttrace
./besttrace -q 1 <ip-address>
```

### SuperBench

중국 네트워크에 최적화된 스크립트로, 중국 본토까지의 속도, 디스크 I/O, 기본 성능을 테스트합니다.

```bash
bash <(curl -Lso- https://git.io/superbench)
```

### YABS

디스크 I/O, Geekbench 점수, 네트워크 대역폭을 빠르게 테스트하는 간결한 스크립트입니다.

```bash
curl -sL yabs.sh | bash
```

### GPU 웹 테스트

WebGL 기반이며 설치가 필요 없습니다. 브라우저에서 여세요: [https://cznull.github.io/vsbm](https://cznull.github.io/vsbm)

<img src="https://raw.githubusercontent.com/mikeyang01/Benchmark_script_for_VPS/master/gpu_stress_test.jpeg" width="300">
