<script def>
{ "navigationBarTitleText": "Apex" }
</script>

<script setup>
import wx from 'wx';
import { track, sample, formatTime } from './simulation.js';

const width = 182;
const height = 106;
const meterSize = 72;
const center = meterSize / 2;
const radius = 30;
const ballRadius = 4;
const green = '#40ff5e';
const strong = 'rgba(64,255,94,0.72)';
const normal = 'rgba(64,255,94,0.48)';
const muted = 'rgba(64,255,94,0.24)';
const minX = Math.min(...track.map(({ x }) => x));
const maxX = Math.max(...track.map(({ x }) => x));
const minY = Math.min(...track.map(({ y }) => y));
const maxY = Math.max(...track.map(({ y }) => y));
const scale = Math.min((width - 18) / (maxX - minX), (height - 12) / (maxY - minY));

function project({ x, y }) {
  return {
    x: width / 2 + (x - (minX + maxX) / 2) * scale,
    y: height / 2 - (y - (minY + maxY) / 2) * scale,
  };
}

function line(ctx, points, color) {
  if (points.length < 2) return;
  ctx.beginPath();
  ctx.moveTo(points[0].x, points[0].y);
  for (let i = 1; i < points.length; i++) ctx.lineTo(points[i].x, points[i].y);
  ctx.strokeStyle = color;
  ctx.stroke();
}

function circle(ctx, x, y, r, color, filled = false) {
  ctx.beginPath();
  ctx.arc(x, y, r, 0, Math.PI * 2);
  if (filled) {
    ctx.fillStyle = color;
    ctx.fill();
  } else {
    ctx.strokeStyle = color;
    ctx.stroke();
  }
}

const outline = track.map(project);
const sf = outline[0];
const tangent = { x: outline[1].x - outline[outline.length - 2].x, y: outline[1].y - outline[outline.length - 2].y };
const tickScale = 5 / Math.hypot(tangent.x, tangent.y);
const sfMark = [-1, 1].map((side) => ({
  x: sf.x - side * tangent.y * tickScale,
  y: sf.y + side * tangent.x * tickScale,
}));

export default {
  data: {
    lap: 'L01', timer: '00:00.00', delta: '0.00 s', deltaLabel: 'DELTA',
    best: '00:10.00', speed: '--', g: '--',
  },
  visible: false,
  ready: false,
  interval: null,
  trackCtx: null,
  meterCtx: null,
  time: 0,
  lastTick: 0,
  trace: null,

  onLoad() {
    this.trace = [];
  },
  onShow() {
    this.visible = true;
    this.startPlayback();
  },
  onReady() {
    this.ready = true;
    this.startPlayback();
  },
  onHide() {
    this.visible = false;
    this.stopPlayback();
  },
  onUnload() {
    this.visible = false;
    this.stopPlayback();
  },
  startPlayback() {
    if (!this.visible || !this.ready || this.interval !== null) return;
    this.trackCtx = wx.createCanvasContext('apex-track');
    this.meterCtx = wx.createCanvasContext('apex-g');
    this.renderFrame();
    this.lastTick = performance.now();
    this.interval = setInterval(() => {
      const now = performance.now();
      this.time += Math.max(0, now - this.lastTick);
      this.lastTick = now;
      this.renderFrame();
    }, 50);
  },
  stopPlayback() {
    if (this.interval !== null) clearInterval(this.interval);
    this.interval = null;
    this.trackCtx = null;
    this.meterCtx = null;
    this.trace = [];
  },
  renderFrame() {
    const frame = sample(this.time);
    const magnitude = Math.hypot(frame.gx, frame.gy);
    const deltaCs = Math.round(Math.abs(frame.deltaMs) / 10) * Math.sign(frame.deltaMs);
    const sign = deltaCs < 0 ? '-' : deltaCs > 0 ? '+' : '';
    this.setData({
      lap: 'L' + String(frame.lapNo).padStart(2, '0'),
      timer: formatTime(frame.lapTimeMs),
      delta: sign + (Math.abs(deltaCs) / 100).toFixed(2) + ' s',
      deltaLabel: deltaCs < 0 ? 'DELTA · 快' : deltaCs > 0 ? 'DELTA · 慢' : 'DELTA',
      best: formatTime(frame.bestLapMs),
      speed: String(Math.round(frame.speedKmh)),
      g: magnitude.toFixed(2) + ' G',
    });
    this.drawTrack(frame);
    this.drawGMeter(frame, magnitude);
  },
  drawTrack(frame) {
    const ctx = this.trackCtx;
    if (!ctx) return;
    const position = project(frame);
    this.trace.push(position);
    if (this.trace.length > 11) this.trace.shift();
    ctx.clearRect(0, 0, width, height);
    ctx.lineWidth = 1;
    line(ctx, outline, strong);
    line(ctx, sfMark, strong);
    line(ctx, this.trace, green);
    circle(ctx, position.x, position.y, 3, green, true);
    ctx.flush();
  },
  drawGMeter(frame, magnitude) {
    const ctx = this.meterCtx;
    if (!ctx) return;
    const c = center;
    const r = radius;
    const travel = r / Math.max(1, magnitude);
    // Right is positive lateral G. Up is forward acceleration.
    const x = c + frame.gx * travel;
    const y = c - frame.gy * travel;
    ctx.clearRect(0, 0, meterSize, meterSize);
    ctx.lineWidth = 1;
    line(ctx, [{ x: c - r, y: c }, { x: c + r, y: c }], muted);
    line(ctx, [{ x: c, y: c - r }, { x: c, y: c + r }], muted);
    circle(ctx, c, c, r, normal);
    circle(ctx, c, c, r / 2, muted);
    line(ctx, [{ x: c, y: c }, { x, y }], normal);
    circle(ctx, x, y, ballRadius, green, true);
    ctx.flush();
  },
};
</script>

<page>
  <view class="hud">
    <view class="header">
      <view class="stack"><text class="label">{{lap}} · LAP TIME</text><text class="timer">{{timer}}</text></view>
      <view class="stack"><text class="label">{{deltaLabel}}</text><text class="number">{{delta}}</text></view>
      <view class="stack right"><text class="label">BEST</text><text class="number">{{best}}</text></view>
    </view>
    <view class="instruments">
      <view class="stack">
        <text class="label">赛道走线</text>
        <canvas id="apex-track" width="182" height="106" class="track"></canvas>
      </view>
      <view class="stack center">
        <text class="label">SPEED · km/h</text>
        <text class="speed">{{speed}}</text>
      </view>
      <view class="stack center">
        <text class="label">G 力 · 1 G</text>
        <canvas id="apex-g" width="72" height="72" class="meter"></canvas>
        <text class="number">{{g}}</text>
      </view>
    </view>
  </view>
</page>

<style>
.hud { width: 100%; height: 100%; box-sizing: border-box; display: flex; flex-direction: column; justify-content: center; padding: 10px 16px; background-color: #000000; }
.header { display: flex; flex-direction: row; justify-content: space-between; align-items: flex-start; padding-bottom: 8px; border-bottom: 1px solid rgba(64,255,94,0.24); }
.instruments { display: flex; flex-direction: row; justify-content: space-between; align-items: flex-start; padding-top: 10px; padding-bottom: 4px; }
.track { width: 182px; height: 106px; }
.meter { width: 72px; height: 72px; }
.stack { display: flex; flex-direction: column; }
.center { align-items: center; }
.right { align-items: flex-end; }
.label { color: rgba(64,255,94,0.72); font-size: 12px; line-height: 16px; }
.number { color: rgba(64,255,94,0.72); font-family: monospace; font-size: 18px; line-height: 24px; }
.speed { color: rgba(64,255,94,0.72); font-family: monospace; font-size: 30px; line-height: 36px; }
.timer { color: #40ff5e; font-family: monospace; font-size: 28px; line-height: 34px; }
</style>
