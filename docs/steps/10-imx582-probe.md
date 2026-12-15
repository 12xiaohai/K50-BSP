# 10 · 跟踪 IMX582 的识别过程

2026-12-15　·　**源码已核对**

**目标**　沿着一次设备探测，弄清通用适配层如何调用 IMX582 的传感器识别函数。这里研究的是源码中的候选路径，尚未采集到这台手机实际执行它的日志。

## 1. 在 Ubuntu 上定位代码

```bash
cd ~/Desktop/K50-BSP/kernel/rubens-s-oss
img=drivers/misc/mediatek/imgsensor
cam=$img/src-v4l2
sensor=$cam/common/rubensimx582_mipi_raw/rubensimx582mipiraw_Sensor.c
grep -nE 'imgsensor_probe\(|search_sensor\(|subdrv_call\(ctx, get_id' "$cam/adaptor-drv.c"
nl -ba "$cam/adaptor-drv.c" | sed -n '315,385p'
nl -ba "$sensor" | sed -n '1089,1126p;3038,3043p;3067,3073p'
grep -n 'RUBENSIMX582_SENSOR_ID' "$img/inc/kd_imgsensor.h"
```

## 2. 跟踪回调

| 文件与行号 | 看什么 |
| --- | --- |
| `adaptor-drv.c:26–36` | 把编译期选中的入口组织成 `imgsensor_subdrvs[]` |
| `adaptor-drv.c:1188、1229` | `imgsensor_probe()` 调用 `search_sensor(ctx)` |
| `adaptor-drv.c:315–365` | 先看设备树 `sensor-names`、`subdrv-name`，相应信息缺失时使用编译期候选表 |
| `adaptor-drv.c:367–384` | 逐个设置候选驱动，依次上电、调用 `get_id`、下电。成功时初始化上下文，所有候选失败则返回 `-EIO` |
| `rubensimx582mipiraw_Sensor.c:3067–3073` | 如果候选是 IMX582，入口的 `.ops` 指向操作表 |
| 同文件 3038–3039 | `.get_id = get_imgsensor_id`，找到函数指针的实现 |
| 同文件 1089 起 | 尝试候选 I²C 地址，读取寄存器并对照预期 ID |

## 3. 读懂 ID 比较

驱动把 `0x0016` 的值作为高字节，`0x0017` 的值作为低字节。假设读到 `0x05` 和 `0x82`，拼接结果为 `(0x05 << 8) | 0x82 = 0x0582`。这是 `inc/kd_imgsensor.h` 中 `RUBENSIMX582_SENSOR_ID` 的值。这个算例没有使用实机读数。

**调试提示**　附近的日志字符串提到 `0x0000` 和 `0x0001`。判断参与 ID 比较的地址时，应看给 `*sensor_id` 赋值的两次 `read_cmos_sensor_8()` 调用。

## 4. 同一份文件的其他入口

| 函数 | 行号 | 后续实验方向 |
| --- | --- | --- |
| `set_shutter()` | 599 | 曝光行数和帧长 |
| `set_gain()` | 752 | 增益换算 |
| `streaming_control()` | 880 | 开始和停止输出 |
| `get_imgsensor_id()` | 1089 | 传感器身份识别 |

以上行号仅对应[固定提交](https://github.com/MiCode/Xiaomi_Kernel_OpenSource/blob/270b84910b941bf75490fccdb5fb2b3021dd7cbf/drivers/misc/mediatek/imgsensor/src-v4l2/common/rubensimx582_mipi_raw/rubensimx582mipiraw_Sensor.c#L1089)。源码更新后优先用函数名重新定位。

---

[开发记录](../README.md)　|　[上一步](09-camera-kbuild.md)　|　[下一步 · 安装并验证编译工具](11-build-tools.md)
