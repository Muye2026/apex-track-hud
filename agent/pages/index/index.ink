<script def>
{
  "navigationBarTitleText": "Device Status"
}
</script>

<script setup>
export default {
  data: {
    batteryLevel: '--',
    chargeState: 'UNKNOWN',
    netLabel: 'UNKNOWN',
    statusText: 'READING DEVICE STATE',
    statusGlyph: '[ ]',
    isLoading: true,
    isError: false,
  },

  battery: null,
  batteryListener: null,
  netListener: null,

  onLoad() {
    this.netListener = () => {
      const type = (navigator.connection && navigator.connection.type) || 'UNKNOWN';
      this.setData({ netLabel: String(type).toUpperCase() });
    };
    navigator.connection.addEventListener('change', this.netListener);
    this.netListener();
    this.refresh();
  },

  onKeyUp(event) {
    if (event.code === 'Enter') {
      event.preventDefault();
      this.refresh();
    }
  },

  refresh() {
    this.setData({
      isLoading: true,
      isError: false,
      statusText: 'READING DEVICE STATE',
      statusGlyph: '[ ]',
    });
    this.readBattery();
  },

  async readBattery() {
    try {
      const manager = await navigator.getBattery();
      this.detachBattery();
      this.battery = manager;
      this.batteryListener = () => this.applyBattery();
      manager.addEventListener('levelchange', this.batteryListener);
      manager.addEventListener('chargingchange', this.batteryListener);
      this.applyBattery();
    } catch (error) {
      this.setData({
        isLoading: false,
        isError: true,
        statusText: 'DATA UNAVAILABLE - RETRY',
        statusGlyph: '[!]',
        batteryLevel: '--',
        chargeState: 'UNKNOWN',
      });
    }
  },

  applyBattery() {
    const manager = this.battery;
    if (!manager) return;
    const level = typeof manager.level === 'number'
      ? Math.round(manager.level * 100) + '%'
      : '--';
    this.setData({
      batteryLevel: level,
      chargeState: manager.charging ? 'CHARGING' : 'DISCHARGING',
      isLoading: false,
      isError: false,
      statusText: 'DEVICE STATE READY',
      statusGlyph: '[+]',
    });
  },

  detachBattery() {
    if (this.battery && this.batteryListener) {
      this.battery.removeEventListener('levelchange', this.batteryListener);
      this.battery.removeEventListener('chargingchange', this.batteryListener);
    }
    this.battery = null;
    this.batteryListener = null;
  },

  onUnload() {
    this.detachBattery();
    if (this.netListener) {
      navigator.connection.removeEventListener('change', this.netListener);
      this.netListener = null;
    }
  },
};
</script>

<page>
  <view class="hud">
    <view class="head">
      <text class="label">DEVICE STATUS</text>
      <text class="caption">ROKID GLASSES / AIUI</text>
    </view>

    <view class="rule"></view>

    <view class="metric">
      <text class="label">BATTERY</text>
      <text class="value">{{batteryLevel}}</text>
      <text class="caption">{{chargeState}}</text>
    </view>

    <view class="rule"></view>

    <view class="row">
      <text class="caption">NET</text>
      <text class="mono">{{netLabel}}</text>
    </view>
    <view class="row">
      <text class="caption">STATE</text>
      <text class="mono">{{statusGlyph}} {{statusText}}</text>
    </view>

    <view class="rule"></view>

    <view class="notice" ink:if="{{isError}}">
      <text class="notice-text">[!] DATA UNAVAILABLE - RETRY TO CONTINUE</text>
    </view>
    <view class="notice" ink:elif="{{isLoading}}">
      <text class="notice-text">[ ] READING DEVICE STATE</text>
    </view>
    <view class="notice" ink:else>
      <text class="notice-text">[+] DEVICE STATE READY</text>
    </view>

    <button class="action" bindtap="refresh">REFRESH</button>
  </view>
</page>

<style>
.hud {
  width: 100%;
  height: 100%;
  box-sizing: border-box;
  display: flex;
  flex-direction: column;
  padding: 12px 16px;
  background-color: #000000;
  color: rgba(64, 255, 94, 0.72);
  font-family: sans-serif;
}

.head {
  display: flex;
  flex-direction: row;
  justify-content: space-between;
  align-items: center;
}

.label {
  font-size: 11px;
  font-weight: 500;
  color: rgba(64, 255, 94, 0.48);
}

.caption {
  font-size: 10px;
  color: rgba(64, 255, 94, 0.48);
}

.value {
  font-family: monospace;
  font-size: 22px;
  font-weight: 500;
  color: #40ff5e;
}

.mono {
  font-family: monospace;
  font-size: 11px;
  color: rgba(64, 255, 94, 0.72);
}

.metric {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.row {
  display: flex;
  flex-direction: row;
  justify-content: space-between;
  align-items: center;
  height: 40px;
}

.rule {
  height: 1px;
  background-color: rgba(64, 255, 94, 0.24);
  margin: 12px 0;
}

.notice {
  border: 1px solid rgba(64, 255, 94, 0.24);
  border-radius: 4px;
  padding: 8px;
  background-color: rgba(64, 255, 94, 0.06);
}

.notice-text {
  font-size: 10px;
  color: rgba(64, 255, 94, 0.72);
}

.action {
  height: 32px;
  margin-top: 16px;
  border: 1px solid rgba(64, 255, 94, 0.48);
  border-radius: 4px;
  background-color: #000000;
  color: rgba(64, 255, 94, 0.72);
  font-size: 11px;
  font-weight: 500;
}

.action:focus {
  border-color: rgba(64, 255, 94, 0.72);
}

.action:active {
  border-color: rgba(64, 255, 94, 0.72);
  background-color: rgba(64, 255, 94, 0.12);
  color: #40ff5e;
}
</style>
