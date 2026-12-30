# Herramientas de benchmark para VPS

[English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | Español

Prueba las especificaciones, la CPU, el disco, la red y la GPU de un VPS.

![Debian 10+](https://img.shields.io/badge/Debian-10%2B-A81D33?logo=debian&logoColor=white)
![Ubuntu 18.04+](https://img.shields.io/badge/Ubuntu-18.04%2B-E95420?logo=ubuntu&logoColor=white)
![Rocky Linux 8+](https://img.shields.io/badge/Rocky%20Linux-8%2B-10B981?logo=rockylinux&logoColor=white)
![AlmaLinux 8+](https://img.shields.io/badge/AlmaLinux-8%2B-0F4266?logo=almalinux&logoColor=white)

Por ahora solo se ha probado en Debian 13 (x86_64).

- **La mayoría solo necesita la [prueba con un comando](#prueba-con-un-comando-recomendada)**: un único script, `bench.sh`, que cubre las pruebas habituales.
- **Para pruebas más detalladas**, consulta las [herramientas individuales](#herramientas-individuales-opcional). Cada una funciona por separado, sin `bench.sh`.

## Prueba con un comando (recomendada)

```bash
curl -fsSL -o bench.sh https://raw.githubusercontent.com/mikeyang01/Benchmark_script_for_VPS/master/bench.sh && bash bench.sh
```

Elige una prueba en el menú o ejecútala directamente:

| Prueba | Comando | Qué hace |
|---|---|---|
| Especificaciones | `bash bench.sh spec` | CPU, memoria, disco, virtualización y ubicación, para compararlos con el plan contratado. Unos segundos |
| Rápida | `bash bench.sh light` | Información del sistema, CPU, disco y red. 1–2 min, no instala nada |
| Completa | `bash bench.sh full` | Geekbench 5, stress-ng, fio, red y GPU. 10–20 min |
| Red | `bash bench.sh network` | Latencia, subida y descarga desde 5 regiones. Hasta unos 700 MB de tráfico |
| CPU | `bash bench.sh cpu` | Velocidad de OpenSSL + Geekbench 5 |
| GPU | `bash bench.sh gpu` | Detección de GPU + clpeak (OpenCL). Se omite si no hay GPU |

`full` y `gpu` pueden instalar paquetes; añade `--no-install` para evitarlo. Geekbench publica su resultado en una página pública; añade `--no-upload` para omitirlo.

## Herramientas individuales (opcional)

Si ya has ejecutado la prueba con un comando, puedes omitir las herramientas marcadas como «Incluida», salvo que quieras cambiar sus parámetros.

| Herramienta | Uso | ¿Incluida en la prueba con un comando? |
|---|---|---|
| [Geekbench 5](#geekbench-5) | Puntuación de CPU | Incluida (`cpu`, `full`) |
| [stress-ng](#stress-ng) | Prueba de estrés de CPU, memoria y E/S | En parte (`full` solo somete a estrés la CPU) |
| [fio](#fio) | Prueba de E/S de disco | Incluida (`full`) |
| [speedtest-cli](#speedtest-cli) | Velocidad hasta el servidor de Speedtest más cercano | No, `network` usa otros servidores |
| [Ookla Speedtest CLI](#ookla-speedtest-cli) | Herramienta oficial de Speedtest para la terminal | No |
| [BestTrace](#besttrace) | Muestra la ruta de red | No |
| [SuperBench](#superbench), [YABS](#yabs) | Otros scripts de pruebas generales | No, son alternativas |
| [Prueba de GPU en la web](#prueba-de-gpu-en-la-web) | Prueba la tarjeta gráfica de un PC de escritorio | No, se ejecuta en el navegador |

### Geekbench 5

Descarga y ejecuta Geekbench 5 en 1–5 minutos aproximadamente y publica el resultado en una página pública. Mide el rendimiento con uno y varios núcleos: AES-XTS, compresión de texto, compresión de imágenes, navegación, HTML5, SQLite, renderizado de PDF, renderizado de texto y aprendizaje automático.

```bash
curl -L -o gk5.sh https://raw.githubusercontent.com/mikeyang01/Benchmark_script_for_VPS/master/geekbench5.sh && bash gk5.sh
```

<img src="https://raw.githubusercontent.com/mikeyang01/Benchmark_script_for_VPS/master/gb5-sample.jpg" width="300">

### speedtest-cli

Elige el servidor con menor latencia y mide la velocidad de descarga y de subida. Procede de [sivel/speedtest-cli](https://github.com/sivel/speedtest-cli) y necesita Python 3.

```bash
curl -L https://raw.githubusercontent.com/sivel/speedtest-cli/master/speedtest.py | python3 -
```

### Ookla Speedtest CLI

La herramienta oficial de Speedtest, con datos de subida, descarga y latencia. Ejecuta `speedtest` después de instalarla.

```bash
sudo apt-get install curl
curl -s https://packagecloud.io/install/repositories/ookla/speedtest-cli/script.deb.sh | sudo bash
sudo apt-get install speedtest
```

### stress-ng

Permite configurar el tipo y la duración de la carga para pruebas de estabilidad.

```bash
sudo apt install -y stress-ng
stress-ng --cpu 4 --io 2 --vm 2 --timeout 60s
```

### fio

Admite distintos modos de lectura y escritura, profundidad de E/S, concurrencia y más.

```bash
sudo apt install -y fio
fio --name=test --size=1G --filename=testfile --bs=4k --rw=randrw --ioengine=libaio --iodepth=64 --runtime=60 --numjobs=4 --group_reporting
```

### BestTrace

Traceroute visual con geolocalización de IP, útil para analizar rutas internacionales.

```bash
wget https://cdn.ipip.net/17mon/besttrace4linux.zip
unzip besttrace4linux.zip
chmod +x besttrace
./besttrace -q 1 <ip-address>
```

### SuperBench

Optimizado para China: prueba la velocidad hacia China continental, la E/S de disco y el rendimiento básico.

```bash
bash <(curl -Lso- https://git.io/superbench)
```

### YABS

Script minimalista que prueba rápidamente la E/S de disco, la puntuación de Geekbench y el ancho de banda.

```bash
curl -sL yabs.sh | bash
```

### Prueba de GPU en la web

Basada en WebGL, sin instalar nada. Ábrela en el navegador: [https://cznull.github.io/vsbm](https://cznull.github.io/vsbm)

<img src="https://raw.githubusercontent.com/mikeyang01/Benchmark_script_for_VPS/master/gpu_stress_test.jpeg" width="300">
