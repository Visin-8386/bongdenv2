import Slider from '@react-native-community/slider';
import { StatusBar } from 'expo-status-bar';
import { useEffect, useMemo, useRef, useState } from 'react';
import {
  Image,
  ImageBackground,
  Pressable,
  SafeAreaView,
  StyleSheet,
  Text,
  useWindowDimensions,
  View,
} from 'react-native';

// Dán địa chỉ IP của ESP32 trực tiếp vào hằng này (ví dụ: '192.168.1.50')
const DEVICE_IP = '192.168.137.1';

export default function App() {
  const { width, height } = useWindowDimensions();
  const [intensity, setIntensity] = useState(0.52);
  const deviceIp = DEVICE_IP;
  const [statusMessage, setStatusMessage] = useState(`Using IP: ${DEVICE_IP}`);
  const [isSending, setIsSending] = useState(false);
  const lastNonZeroIntensity = useRef(0.52);
  const isSendingRef = useRef(false);
  const skipPollingUntilRef = useRef(0);

  const baseWidth = 360;
  const baseHeight = 800;
  const sx = width / baseWidth;
  const sy = height / baseHeight;

  const scaleX = (value: number) => value * sx;
  const scaleY = (value: number) => value * sy;
  const scaleFont = (value: number) => value * Math.min(sx, sy);

  const isOn = intensity > 0.001;
  const isStrongLight = intensity >= 0.8;

  const glowStyle = useMemo(() => {
    return {
      opacity: 0.95 * intensity,
      top: 67 - (58 * intensity),
      width: 360,
      height: 488 + (137 * intensity),
    };
  }, [intensity]);

  const sliderFillWidth = 224 * intensity;
  const sliderKnobSize = 10;
  const sliderKnobLeft = Math.max(0, Math.min(224 - sliderKnobSize, sliderFillWidth - sliderKnobSize / 2));

  // IP được hard-code vào `DEVICE_IP`; không dùng AsyncStorage nữa.

  const getBaseUrl = () => {
    const trimmed = deviceIp.trim();
    if (!trimmed) {
      return '';
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return `http://${trimmed}`;
  };

  const fetchWithTimeout = async (url: string, timeoutMs = 3000) => {
    const controller = new AbortController();
    const timeoutId = setTimeout(() => controller.abort(), timeoutMs);
    try {
      const response = await fetch(url, { signal: controller.signal });
      return response;
    } finally {
      clearTimeout(timeoutId);
    }
  };

  const syncState = async (force = false) => {
    const baseUrl = getBaseUrl();
    if (!baseUrl) {
      setStatusMessage('Ban can nhap IP ESP32 truoc');
      return;
    }

    // Skip polling while a command is in flight or right after sending.
    if (!force && (isSendingRef.current || Date.now() < skipPollingUntilRef.current)) {
      return;
    }

    try {
      const response = await fetchWithTimeout(`${baseUrl}/state`);
      if (!response.ok) {
        throw new Error(`HTTP ${response.status}`);
      }
      const data = await response.json() as { on?: boolean };
      const on = !!data.on;
      
      setIntensity(prev => {
        const prevIsOn = prev > 0.001;
        if (prevIsOn !== on) {
          return on ? lastNonZeroIntensity.current : 0;
        }
        return prev;
      });
      
      setStatusMessage(`Dong bo thanh cong: den ${on ? 'ON' : 'OFF'}`);
    } catch {
      setStatusMessage('Khong ket noi duoc ESP32. Kiem tra IP/Wi-Fi.');
    }
  };

  // Không cần hàm lưu IP — địa chỉ lấy từ hằng `DEVICE_IP`.

  const sendLightState = async (turnOn: boolean) => {
    if (isSendingRef.current) {
      return false;
    }

    const baseUrl = getBaseUrl();
    if (!baseUrl) {
      setStatusMessage('Ban can nhap IP ESP32 truoc');
      return false;
    }

    isSendingRef.current = true;
    setIsSending(true);
    try {
      const response = await fetchWithTimeout(`${baseUrl}/light?on=${turnOn ? 1 : 0}`);
      if (!response.ok) {
        throw new Error(`HTTP ${response.status}`);
      }
      setStatusMessage(`Gui lenh thanh cong: ${turnOn ? 'ON' : 'OFF'}`);
      skipPollingUntilRef.current = Date.now() + 1500;
      return true;
    } catch {
      setStatusMessage('Gui lenh that bai. Kiem tra ket noi va IP.');
      return false;
    } finally {
      isSendingRef.current = false;
      setIsSending(false);
    }
  };

  const handleToggle = async () => {
    if (isSendingRef.current) {
      return;
    }

    if (isOn) {
      const ok = await sendLightState(false);
      if (ok) {
        setIntensity(0);
        await syncState(true);
      }
      return;
    }

    const ok = await sendLightState(true);
    if (ok) {
      setIntensity(lastNonZeroIntensity.current);
      await syncState(true);
    }
  };

  const handleIntensityChange = (value: number) => {
    setIntensity(value);
    if (value > 0.001) {
      lastNonZeroIntensity.current = value;
    }
  };

  const handleIntensityComplete = async (value: number) => {
    if (isSendingRef.current) {
      return;
    }

    const ok = await sendLightState(value > 0.001);
    if (ok) {
      await syncState(true);
    }
  };

  useEffect(() => {
    // Gọi một lần khi khởi động
    syncState();
    
    // Đặt chu kỳ gọi 2 giây một lần để đảm bảo nếu công tắc vật lý thay đổi, App cũng cập nhật.
    const interval = setInterval(() => {
      void syncState();
    }, 2000);
    return () => clearInterval(interval);
  }, []);

  return (
    <SafeAreaView style={styles.screen}>
      <StatusBar style="light" />

      <ImageBackground
        source={require('./assets/hinh2/Rectangle 1.png')}
        imageStyle={{ opacity: 0 }}
        style={[
          styles.card,
          {
            width,
            height,
            borderRadius: 0,
          },
        ]}
      >
        <Image
          source={require('./assets/hinh3/Ellipse 1.png')}
          style={[
            styles.glow,
            {
              top: scaleY(glowStyle.top),
              width: scaleX(glowStyle.width),
              height: scaleY(glowStyle.height),
              opacity: glowStyle.opacity,
            },
          ]}
          resizeMode="stretch"
        />

        <View style={styles.headerRow}>
          <Image
            source={require('./assets/hinh1/asicon/outline/arrow-left.png')}
            style={[
              styles.backIcon,
              {
                width: scaleX(24),
                height: scaleY(24),
              },
            ]}
            resizeMode="contain"
          />
          <Text
            style={[
              styles.title,
              {
                marginLeft: scaleX(10),
                fontSize: scaleFont(18),
                lineHeight: scaleFont(22),
              },
            ]}
          >
            Kitchen
          </Text>
        </View>

        {/* ESP32 IP display removed from UI; IP is set via DEVICE_IP constant */}

        <View
          style={{
            position: 'absolute',
            left: scaleX(124),
            top: -scaleY(45),
            width: scaleX(199),
            height: scaleY(327),
            zIndex: 1,
          }}
        >
          <Image
            source={require('./assets/hinh3/lamp 1.png')}
            style={{ width: '100%', height: '100%' }}
            resizeMode="contain"
          />

          <Image
            source={require('./assets/hinh3/Vector 1.png')}
            style={{
              position: 'absolute',
              width: scaleX(78),
              height: scaleY(29),
              left: (scaleX(199) - scaleX(78)) / 2,
              top: scaleY(327) * 0.87,
              opacity: 1,
            }}
            resizeMode="contain"
          />
        </View>

        <View style={styles.infoBlock}>
          <Text
            style={[
              styles.infoText,
              {
                fontSize: scaleFont(18),
                lineHeight: scaleFont(22),
              },
            ]}
          >
            Island Kitchen Bar
          </Text>
          <Text
            style={[
              styles.infoText,
              {
                fontSize: scaleFont(18),
                lineHeight: scaleFont(22),
              },
            ]}
          >
            Smart Wall Socket
          </Text>
        </View>

        <View style={styles.switchRow}>
          <Pressable
            onPress={handleToggle}
            disabled={isSending}
            style={[
              styles.switchTrack,
              isOn && styles.switchTrackOn,
              isSending && styles.switchTrackDisabled,
              {
                width: scaleX(70),
                height: scaleY(28),
                borderRadius: scaleY(23),
                paddingHorizontal: scaleX(2),
              },
            ]}
          >
            <View
              style={[
                styles.switchThumb,
                isOn && styles.switchThumbOn,
                {
                  width: scaleX(24),
                  height: scaleY(24),
                  borderRadius: scaleY(12),
                },
              ]}
            />
          </Pressable>
          <Text
            style={[
              styles.switchLabel,
              {
                marginLeft: scaleX(12),
                fontSize: scaleFont(16),
                lineHeight: scaleFont(19),
              },
            ]}
          >
            {isOn ? 'ON' : 'OFF'}
          </Text>
        </View>

        <View style={styles.sliderBlock}>
          <Text
            style={[
              styles.sliderTitle,
              {
                fontSize: scaleFont(16),
                lineHeight: scaleFont(19),
                marginBottom: scaleY(12),
              },
            ]}
          >
            Light Intensity
          </Text>
          <View style={styles.sliderRow}>
            <Image
              source={require('./assets/hinh2/icons8_light 1.png')}
              style={{ width: scaleX(34), height: scaleY(34) }}
              resizeMode="contain"
            />

            <View
              style={[
                styles.sliderTrackWrap,
                {
                  width: scaleX(224),
                  height: scaleY(34),
                  marginHorizontal: scaleX(2),
                },
              ]}
            >
              <View style={[styles.sliderTrackBase, { width: scaleX(224), top: scaleY(16) }]} />
              <View
                style={[
                  styles.sliderTrackFill,
                  {
                    width: scaleX(sliderFillWidth),
                    top: scaleY(16),
                  },
                ]}
              />
                <View
                  style={[
                    styles.sliderKnob,
                    {
                      width: scaleX(sliderKnobSize),
                      height: scaleY(sliderKnobSize),
                      borderRadius: scaleY(sliderKnobSize / 2),
                      left: scaleX(sliderKnobLeft),
                      top: scaleY(16 - sliderKnobSize / 2),
                    },
                  ]}
                />
              <Slider
                style={{ width: scaleX(224), height: scaleY(34) }}
                minimumValue={0}
                maximumValue={1}
                value={intensity}
                disabled={isSending}
                onValueChange={handleIntensityChange}
                onSlidingComplete={handleIntensityComplete}
                minimumTrackTintColor="transparent"
                maximumTrackTintColor="transparent"
                  thumbTintColor="transparent"
              />
            </View>

            <Image
              source={require('./assets/hinh2/icons8_light 2.png')}
              style={{ width: scaleX(34), height: scaleY(34) }}
              resizeMode="contain"
            />
          </View>
        </View>

        <Text
          style={[
            styles.statusText,
            {
              left: scaleX(28),
              right: scaleX(28),
              bottom: scaleY(22),
              fontSize: scaleFont(12),
              lineHeight: scaleFont(16),
            },
          ]}
        >
          {statusMessage}
        </Text>
      </ImageBackground>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  screen: {
    flex: 1,
    backgroundColor: '#324539',
  },
  card: {
    backgroundColor: '#324539',
    position: 'relative',
    // overflow: 'hidden', removed so lamp wire doesn't get clipped at the top
  },
  glow: {
    position: 'absolute',
    left: 0,
  },
  headerRow: {
    position: 'absolute',
    top: '4.875%',
    left: '6.111%',
    flexDirection: 'row',
    alignItems: 'center',
  },
  configBlock: {
    position: 'absolute',
    top: '10%',
    left: '7.777%',
    width: '84.444%',
  },
  backIcon: {},
  title: {
    color: '#FFFFFF',
    fontWeight: '500',
  },
  lamp: { position: 'absolute' },
  lampCore: {
    position: 'absolute',
  },
  infoBlock: {
    position: 'absolute',
    left: '7.777%',
    top: '59.5%',
  },
  infoText: {
    color: '#FFFFFF',
    fontWeight: '500',
  },
  switchRow: {
    position: 'absolute',
    left: '7.777%',
    top: '68.5%',
    flexDirection: 'row',
    alignItems: 'center',
  },
  switchTrack: {
    backgroundColor: 'rgba(193, 193, 193, 0.5)',
    justifyContent: 'center',
  },
  switchTrackOn: {
    backgroundColor: '#AEC1B7',
  },
  switchTrackDisabled: {
    opacity: 0.55,
  },
  switchThumb: {
    backgroundColor: '#FFFFFF',
    alignSelf: 'flex-start',
  },
  switchThumbOn: {
    alignSelf: 'flex-end',
    backgroundColor: '#335B42',
  },
  switchLabel: {
    color: '#FFFFFF',
    fontWeight: '500',
  },
  sliderBlock: {
    position: 'absolute',
    left: '7.777%',
    top: '77%',
    width: '84.444%',
  },
  sliderTitle: {
    color: '#FFFFFF',
    fontWeight: '500',
  },
  sliderRow: {
    flexDirection: 'row',
    alignItems: 'center',
  },
  sliderTrackWrap: {
    justifyContent: 'center',
  },
  sliderTrackBase: {
    position: 'absolute',
    height: 2,
    backgroundColor: '#335B42',
    left: 0,
  },
  sliderTrackFill: {
    position: 'absolute',
    height: 2,
    backgroundColor: '#FFFFFF',
    left: 0,
  },
  sliderKnob: {
    position: 'absolute',
    backgroundColor: '#FFFFFF',
  },
  statusText: {
    position: 'absolute',
    color: 'rgba(255,255,255,0.9)',
    textAlign: 'left',
  },
});
