<script def>
{
  "widget": { "family": "1x1" }
}
</script>

<script setup>
export default {
  data: {
    level: '--',
    chargeState: 'UNKNOWN',
    isError: false,
  },

  battery: null,
  listener: null,

  onCreate(options) {},

  onAttach() {
    this.refresh();
  },

  onDetach() {
    this.detach();
  },

  onDestroy() {
    this.detach();
  },

  async refresh() {
    try {
      const manager = await navigator.getBattery();
      this.detach();
      this.battery = manager;
      this.listener = () => this.apply();
      manager.addEventListener('levelchange', this.listener);
      manager.addEventListener('chargingchange', this.listener);
      this.apply();
    } catch (error) {
      this.setData({ level: '--', chargeState: 'UNKNOWN', isError: true });
    }
  },

  apply() {
    const manager = this.battery;
    if (!manager) return;
    const level = typeof manager.level === 'number'
      ? Math.round(manager.level * 100) + '%'
      : '--';
    this.setData({
      level: level,
      chargeState: manager.charging ? 'CHARGING' : 'DISCHARGING',
      isError: false,
    });
  },

  detach() {
    if (this.battery && this.listener) {
      this.battery.removeEventListener('levelchange', this.listener);
      this.battery.removeEventListener('chargingchange', this.listener);
    }
    this.battery = null;
    this.listener = null;
  },
};
</script>

<widget>
  <view class="widget">
    <text class="label">BATTERY</text>
    <text class="value">{{level}}</text>
    <view class="state-error" ink:if="{{isError}}">
      <text class="state-text">[!] UNAVAILABLE</text>
    </view>
    <view class="state-ok" ink:else>
      <text class="state-text">[+] {{chargeState}}</text>
    </view>
  </view>
</widget>

<style>
.widget {
  width: 100%;
  height: 100%;
  box-sizing: border-box;
  display: flex;
  flex-direction: column;
  justify-content: space-between;
  padding: 8px 12px;
  background-color: #000000;
  color: rgba(64, 255, 94, 0.72);
  font-family: sans-serif;
}

.label {
  font-size: 10px;
  font-weight: 500;
  color: rgba(64, 255, 94, 0.48);
}

.value {
  font-family: monospace;
  font-size: 22px;
  font-weight: 500;
  color: #40ff5e;
}

.state-text {
  font-size: 10px;
  color: rgba(64, 255, 94, 0.72);
}

.state-ok {
  border-top: 1px solid rgba(64, 255, 94, 0.24);
  padding-top: 4px;
}

.state-error {
  border: 1px dashed rgba(64, 255, 94, 0.72);
  border-radius: 4px;
  padding: 4px;
  background-color: rgba(64, 255, 94, 0.06);
}
</style>
