/**
 * Everest Solar 3D Card
 * Zero-WebGL, zero-RAF 3D isometric solar energy flow card for Home Assistant.
 */
class EverestSolar3DCard extends HTMLElement {
  static getStubConfig() {
    return {
      pv_power: "sensor.solis_s6_eh1p_total_pv_power",
      pv_today: "sensor.solis_s6_eh1p_pv_today_energy_generation",
      battery_soc: "sensor.solis_s6_eh1p_battery_soc",
      battery_charge: "sensor.solis_s6_eh1p_battery_charge_power",
      battery_discharge: "sensor.solis_s6_eh1p_battery_discharge_power",
      grid_power: "sensor.solis_grid_power_balance",
      house_power: "sensor.solis_s6_eh1p_household_load_power",
      sun: "sun.sun",
      day_image: "/local/everest-solar-3d-day.webp?v=1",
      night_image: "/local/everest-solar-3d-night.webp?v=1",
    };
  }

  constructor() {
    super();
    this.attachShadow({ mode: "open" });
    this._hass = null;
    this._config = {};
    this._lastSig = "";
    this._built = false;
  }

  setConfig(config) {
    const defaults = EverestSolar3DCard.getStubConfig();
    this._config = {
      ...defaults,
      tesla_power: "sensor.tesla_wall_connector_total_power",
      fridge_power: "sensor.potencia_nevera",
      freezer_power: "sensor.potencia_congelador",
      pool_power: "sensor.shelly1pmminig4_e4b06371930c_power",
      ...config,
    };
    this._lastSig = "";
    if (!this._built) {
      this._buildDOM();
    }
    if (this._hass) {
      this._update();
    }
  }

  set hass(hass) {
    this._hass = hass;
    if (!this._built) {
      this._buildDOM();
    }
    this._update();
  }

  getCardSize() {
    return 6;
  }

  _state(entityId) {
    return this._hass?.states?.[entityId] ?? null;
  }

  _num(entityId) {
    const s = this._state(entityId);
    if (!s) return 0;
    const v = Number(s.state);
    return Number.isFinite(v) ? v : 0;
  }

  _watts(entityId) {
    const s = this._state(entityId);
    if (!s) return 0;
    const v = Number(s.state);
    if (!Number.isFinite(v)) return 0;
    const unit = String(s.attributes?.unit_of_measurement ?? "").trim().toLowerCase();
    if (unit === "kw") return v * 1000;
    if (unit === "mw") return v * 1000000;
    return v;
  }

  _fmtPower(w) {
    const abs = Math.abs(w);
    if (abs >= 1000) {
      return `${(w / 1000).toFixed(2).replace(".", ",")} kW`;
    }
    return `${Math.round(w)} W`;
  }

  _fmtKwh(v) {
    return `${v.toFixed(1).replace(".", ",")} kWh`;
  }

  _fmtTime(iso) {
    if (!iso) return "--:--";
    const d = new Date(iso);
    if (Number.isNaN(d.getTime())) return "--:--";
    return d.toLocaleTimeString("es-ES", { hour: "2-digit", minute: "2-digit" });
  }

  _flowDur(watts) {
    const abs = Math.abs(watts);
    if (abs <= 15) return "2.8s";
    const clamped = Math.min(4500, Math.max(50, abs));
    const t = 2.6 - ((clamped - 50) / 4450) * 1.7;
    return `${t.toFixed(2)}s`;
  }

  _moreInfo(entityId) {
    if (!entityId) return;
    this.dispatchEvent(
      new CustomEvent("hass-more-info", {
        detail: { entityId },
        bubbles: true,
        composed: true,
      })
    );
  }

  _sunProgress(sunObj) {
    if (!sunObj) return { t: 0.5, isDay: true };
    const isDay = sunObj.state === "above_horizon";
    const attrs = sunObj.attributes || {};
    const elev = Number(attrs.elevation);
    const now = Date.now();
    const rising = attrs.next_rising ? Date.parse(attrs.next_rising) : NaN;
    const setting = attrs.next_setting ? Date.parse(attrs.next_setting) : NaN;

    if (isDay && Number.isFinite(setting)) {
      const dayLen = 11 * 3600 * 1000;
      const start = Number.isFinite(rising) && rising < setting ? rising : setting - dayLen;
      const span = Math.max(3600 * 1000, setting - start);
      const t = Math.min(0.96, Math.max(0.04, (now - start) / span));
      return { t, isDay: true };
    }
    if (!isDay && Number.isFinite(rising)) {
      const nightLen = 13 * 3600 * 1000;
      const start = Number.isFinite(setting) && setting < rising ? setting : rising - nightLen;
      const span = Math.max(3600 * 1000, rising - start);
      const t = Math.min(0.96, Math.max(0.04, (now - start) / span));
      return { t, isDay: false };
    }
    if (Number.isFinite(elev)) {
      const t = Math.min(0.95, Math.max(0.05, (elev + 45) / 90));
      return { t, isDay };
    }
    return { t: 0.5, isDay };
  }

  _quadPoint(t, p0, p1, p2) {
    const u = 1 - t;
    return {
      x: u * u * p0.x + 2 * u * t * p1.x + t * t * p2.x,
      y: u * u * p0.y + 2 * u * t * p1.y + t * t * p2.y,
    };
  }

  _buildDOM() {
    this._built = true;
    const c = this._config;
    this.shadowRoot.innerHTML = `
      <style>
        :host {
          display: block;
          --g-bg: var(--ha-card-background, #1c1f23);
          --g-border: var(--ha-card-border-color, #2a2e33);
          --g-text: var(--primary-text-color, #f2f3f4);
          --g-muted: var(--secondary-text-color, #a6adb4);
          --g-amber: #e7a93c;
          --g-green: #6fcf97;
          --g-red: #eb6f6f;
          --g-blue: #56ccf2;
        }
        ha-card {
          background: var(--g-bg);
          border: 1px solid var(--g-border);
          border-radius: var(--ha-card-border-radius, 12px);
          overflow: hidden;
          color: var(--g-text);
          box-shadow: none;
        }
        .stage {
          position: relative;
          width: 100%;
          aspect-ratio: 16 / 9;
          background: #1c1f23;
          overflow: hidden;
        }
        .scene-img {
          position: absolute;
          inset: 0;
          width: 100%;
          height: 100%;
          object-fit: cover;
          pointer-events: none;
          transition: opacity 0.6s ease;
        }
        .scene-img.night {
          opacity: 0;
        }
        .stage.is-night .scene-img.day {
          opacity: 0;
        }
        .stage.is-night .scene-img.night {
          opacity: 1;
        }
        .vignette {
          position: absolute;
          inset: 0;
          pointer-events: none;
          background: radial-gradient(ellipse at center, transparent 62%, #1c1f23 100%);
        }
        .pv-glow {
          position: absolute;
          left: 42%;
          top: 8%;
          width: 34%;
          height: 24%;
          border-radius: 50%;
          background: radial-gradient(circle, rgba(231, 169, 60, 0.28) 0%, transparent 72%);
          pointer-events: none;
          opacity: 0;
          transition: opacity 0.5s ease;
        }
        .overlay-svg {
          position: absolute;
          inset: 0;
          width: 100%;
          height: 100%;
          pointer-events: none;
        }
        .arc-track {
          fill: none;
          stroke: rgba(166, 173, 180, 0.2);
          stroke-width: 1.5;
          stroke-dasharray: 4 5;
        }
        .flow-base {
          fill: none;
          stroke: rgba(255, 255, 255, 0.08);
          stroke-width: 2;
          stroke-linecap: round;
        }
        .flow-line {
          fill: none;
          stroke-width: 2.6;
          stroke-linecap: round;
          stroke-dasharray: 8 10;
          opacity: 0;
          transition: opacity 0.3s ease;
          animation: flowForward var(--dur, 1.8s) linear infinite;
          animation-play-state: paused;
        }
        .flow-line.active {
          opacity: 0.95;
          animation-play-state: running;
        }
        .flow-line.reverse {
          animation-name: flowReverse;
        }
        @keyframes flowForward {
          from { stroke-dashoffset: 36; }
          to { stroke-dashoffset: 0; }
        }
        @keyframes flowReverse {
          from { stroke-dashoffset: 0; }
          to { stroke-dashoffset: 36; }
        }
        @media (prefers-reduced-motion: reduce) {
          .flow-line { animation: none !important; stroke-dasharray: none; }
        }
        .chip {
          position: absolute;
          display: flex;
          align-items: center;
          gap: 8px;
          min-height: 44px;
          padding: 6px 10px;
          border-radius: 10px;
          background: rgba(22, 25, 29, 0.9);
          border: 1px solid var(--g-border);
          color: var(--g-text);
          cursor: pointer;
          font: inherit;
          text-align: left;
          z-index: 2;
          -webkit-tap-highlight-color: transparent;
        }
        .chip:active {
          transform: scale(0.98);
        }
        .chip-solar { left: 12px; top: 12px; }
        .chip-battery { right: 12px; top: 12px; }
        .chip-grid { left: 12px; bottom: 12px; }
        .chip-house { right: 12px; bottom: 12px; }
        .chip-icon {
          width: 28px;
          height: 28px;
          border-radius: 8px;
          display: grid;
          place-items: center;
          background: rgba(255, 255, 255, 0.05);
          flex-shrink: 0;
        }
        .chip-icon ha-icon {
          --mdc-icon-size: 18px;
        }
        .chip-meta {
          display: grid;
          gap: 1px;
          line-height: 1.2;
        }
        .chip-label {
          font-size: 11px;
          color: var(--g-muted);
          font-weight: 500;
        }
        .chip-val {
          font-size: 13px;
          font-weight: 700;
          white-space: nowrap;
        }
        .chip-sub {
          font-size: 11px;
          color: var(--g-muted);
          white-space: nowrap;
        }
        .strip {
          display: flex;
          flex-wrap: wrap;
          align-items: center;
          justify-content: space-between;
          gap: 8px;
          padding: 10px 12px;
          border-top: 1px solid var(--g-border);
          background: #181b1e;
        }
        .sun-times {
          display: flex;
          align-items: center;
          gap: 12px;
          font-size: 12px;
          color: var(--g-muted);
        }
        .sun-item {
          display: inline-flex;
          align-items: center;
          gap: 4px;
        }
        .sun-item ha-icon {
          --mdc-icon-size: 15px;
          color: var(--g-amber);
        }
        .pills {
          display: flex;
          flex-wrap: wrap;
          gap: 6px;
        }
        .pill {
          display: inline-flex;
          align-items: center;
          gap: 5px;
          min-height: 30px;
          padding: 4px 9px;
          border-radius: 8px;
          background: #1c1f23;
          border: 1px solid var(--g-border);
          color: var(--g-text);
          font: inherit;
          font-size: 12px;
          cursor: pointer;
        }
        .pill ha-icon {
          --mdc-icon-size: 14px;
          color: var(--g-muted);
        }
        .pill.on ha-icon {
          color: var(--g-amber);
        }
        @media (max-width: 540px) {
          .stage { aspect-ratio: 4 / 3; }
          .chip { padding: 5px 8px; gap: 6px; }
          .chip-val { font-size: 12px; }
          .chip-sub { font-size: 10px; }
        }
      </style>
      <ha-card>
        <div class="stage" data-stage>
          <img class="scene-img day" src="${c.day_image}" alt="Casa de día" loading="eager" decoding="async" />
          <img class="scene-img night" src="${c.night_image}" alt="Casa de noche" loading="eager" decoding="async" />
          <div class="pv-glow" data-pv-glow></div>
          <div class="vignette"></div>
          <svg class="overlay-svg" viewBox="0 0 800 450" preserveAspectRatio="xMidYMid slice">
            <path class="arc-track" d="M 110 88 Q 400 12 690 88" />
            <circle data-orb-halo cx="400" cy="50" r="14" fill="rgba(231, 169, 60, 0.22)" />
            <circle data-orb-core cx="400" cy="50" r="6.5" fill="#e7a93c" />

            <path class="flow-base" d="M 448 92 Q 422 162 400 232" />
            <path class="flow-base" d="M 485 102 Q 565 162 612 272" />
            <path class="flow-base" d="M 602 288 Q 515 282 428 265" />
            <path class="flow-base" d="M 122 318 Q 228 298 332 272" />

            <path data-flow="solar-house" class="flow-line" stroke="#e7a93c" d="M 448 92 Q 422 162 400 232" />
            <path data-flow="solar-bat" class="flow-line" stroke="#6fcf97" d="M 485 102 Q 565 162 612 272" />
            <path data-flow="bat-house" class="flow-line" stroke="#6fcf97" d="M 602 288 Q 515 282 428 265" />
            <path data-flow="grid-house" class="flow-line" stroke="#eb6f6f" d="M 122 318 Q 228 298 332 272" />
          </svg>

          <button type="button" class="chip chip-solar" data-chip="solar">
            <span class="chip-icon" style="color: var(--g-amber)"><ha-icon icon="mdi:solar-power-variant"></ha-icon></span>
            <span class="chip-meta">
              <span class="chip-label">Solar</span>
              <span class="chip-val" data-val="solar">--</span>
              <span class="chip-sub" data-sub="solar">--</span>
            </span>
          </button>

          <button type="button" class="chip chip-battery" data-chip="battery">
            <span class="chip-icon" data-icon="battery" style="color: var(--g-green)"><ha-icon icon="mdi:battery-high"></ha-icon></span>
            <span class="chip-meta">
              <span class="chip-label">Batería</span>
              <span class="chip-val" data-val="battery">--</span>
              <span class="chip-sub" data-sub="battery">--</span>
            </span>
          </button>

          <button type="button" class="chip chip-grid" data-chip="grid">
            <span class="chip-icon" data-icon="grid" style="color: var(--g-red)"><ha-icon icon="mdi:transmission-tower"></ha-icon></span>
            <span class="chip-meta">
              <span class="chip-label">Red</span>
              <span class="chip-val" data-val="grid">--</span>
              <span class="chip-sub" data-sub="grid">--</span>
            </span>
          </button>

          <button type="button" class="chip chip-house" data-chip="house">
            <span class="chip-icon" style="color: var(--g-text)"><ha-icon icon="mdi:home-lightning-bolt-outline"></ha-icon></span>
            <span class="chip-meta">
              <span class="chip-label">Casa</span>
              <span class="chip-val" data-val="house">--</span>
              <span class="chip-sub" data-sub="house">--</span>
            </span>
          </button>
        </div>

        <div class="strip">
          <div class="sun-times">
            <span class="sun-item"><ha-icon icon="mdi:weather-sunset-up"></ha-icon><span data-sunrise>--:--</span></span>
            <span class="sun-item"><ha-icon icon="mdi:weather-sunset-down"></ha-icon><span data-sunset>--:--</span></span>
          </div>
          <div class="pills">
            <button type="button" class="pill" data-pill="tesla"><ha-icon icon="mdi:ev-station"></ha-icon><span>Tesla</span><strong data-pill-val="tesla">--</strong></button>
            <button type="button" class="pill" data-pill="fridge"><ha-icon icon="mdi:fridge-outline"></ha-icon><span>Nevera</span><strong data-pill-val="fridge">--</strong></button>
            <button type="button" class="pill" data-pill="freezer"><ha-icon icon="mdi:snowflake"></ha-icon><span>Cong.</span><strong data-pill-val="freezer">--</strong></button>
            <button type="button" class="pill" data-pill="pool"><ha-icon icon="mdi:water-pump"></ha-icon><span>Depur.</span><strong data-pill-val="pool">--</strong></button>
          </div>
        </div>
      </ha-card>
    `;

    const r = this.shadowRoot;
    r.querySelector('[data-chip="solar"]').addEventListener("click", () => this._moreInfo(c.pv_power));
    r.querySelector('[data-chip="battery"]').addEventListener("click", () => this._moreInfo(c.battery_soc));
    r.querySelector('[data-chip="grid"]').addEventListener("click", () => this._moreInfo(c.grid_power));
    r.querySelector('[data-chip="house"]').addEventListener("click", () => this._moreInfo(c.house_power));
    r.querySelector('[data-pill="tesla"]').addEventListener("click", () => this._moreInfo(c.tesla_power));
    r.querySelector('[data-pill="fridge"]').addEventListener("click", () => this._moreInfo(c.fridge_power));
    r.querySelector('[data-pill="freezer"]').addEventListener("click", () => this._moreInfo(c.freezer_power));
    r.querySelector('[data-pill="pool"]').addEventListener("click", () => this._moreInfo(c.pool_power));
  }

  _update() {
    if (!this._hass || !this._built) return;
    const c = this._config;
    const tracked = [
      c.pv_power, c.pv_today, c.battery_soc, c.battery_charge, c.battery_discharge,
      c.grid_power, c.house_power, c.sun, c.tesla_power, c.fridge_power, c.freezer_power, c.pool_power,
    ];
    const sig = tracked.map((id) => {
      const s = this._state(id);
      return s ? `${s.state}:${s.attributes?.unit_of_measurement ?? ""}:${s.attributes?.elevation ?? ""}` : "";
    }).join("|");
    if (sig === this._lastSig) return;
    this._lastSig = sig;

    const r = this.shadowRoot;
    const pv = this._watts(c.pv_power);
    const pvToday = this._num(c.pv_today);
    const soc = Math.round(this._num(c.battery_soc));
    const batChg = this._watts(c.battery_charge);
    const batDis = this._watts(c.battery_discharge);
    const grid = this._watts(c.grid_power);
    const house = this._watts(c.house_power);

    const sunObj = this._state(c.sun);
    const { t, isDay } = this._sunProgress(sunObj);

    const stage = r.querySelector("[data-stage]");
    stage.classList.toggle("is-night", !isDay);

    const glow = r.querySelector("[data-pv-glow]");
    glow.style.opacity = pv > 50 ? String(Math.min(0.95, pv / 3500)) : "0";

    const pt = this._quadPoint(t, { x: 110, y: 88 }, { x: 400, y: 12 }, { x: 690, y: 88 });
    const halo = r.querySelector("[data-orb-halo]");
    const core = r.querySelector("[data-orb-core]");
    halo.setAttribute("cx", pt.x.toFixed(1));
    halo.setAttribute("cy", pt.y.toFixed(1));
    core.setAttribute("cx", pt.x.toFixed(1));
    core.setAttribute("cy", pt.y.toFixed(1));
    halo.setAttribute("fill", isDay ? "rgba(231, 169, 60, 0.24)" : "rgba(166, 173, 180, 0.2)");
    core.setAttribute("fill", isDay ? "#e7a93c" : "#a6adb4");

    const fSolarHouse = r.querySelector('[data-flow="solar-house"]');
    const fSolarBat = r.querySelector('[data-flow="solar-bat"]');
    const fBatHouse = r.querySelector('[data-flow="bat-house"]');
    const fGridHouse = r.querySelector('[data-flow="grid-house"]');

    fSolarHouse.classList.toggle("active", pv > 15);
    fSolarHouse.style.setProperty("--dur", this._flowDur(pv));

    fSolarBat.classList.toggle("active", pv > 15 && batChg > 15);
    fSolarBat.style.setProperty("--dur", this._flowDur(batChg));

    const batActive = batDis > 15 || (batChg > 15 && pv <= 15);
    fBatHouse.classList.toggle("active", batActive);
    fBatHouse.classList.toggle("reverse", batChg > 15 && pv <= 15);
    fBatHouse.style.setProperty("--dur", this._flowDur(Math.max(batDis, batChg)));

    const gridActive = Math.abs(grid) > 15;
    fGridHouse.classList.toggle("active", gridActive);
    fGridHouse.classList.toggle("reverse", grid < -15);
    fGridHouse.setAttribute("stroke", grid < -15 ? "#56ccf2" : "#eb6f6f");
    fGridHouse.style.setProperty("--dur", this._flowDur(grid));

    r.querySelector('[data-val="solar"]').textContent = this._fmtPower(pv);
    r.querySelector('[data-sub="solar"]').textContent = `Hoy ${this._fmtKwh(pvToday)}`;

    r.querySelector('[data-val="battery"]').textContent = `${soc}%`;
    const batSub = batChg > 15 ? `Cargando ${this._fmtPower(batChg)}` : batDis > 15 ? `Descargando ${this._fmtPower(batDis)}` : "En espera";
    r.querySelector('[data-sub="battery"]').textContent = batSub;
    r.querySelector('[data-icon="battery"]').style.color = soc <= 15 ? "var(--g-amber)" : "var(--g-green)";

    r.querySelector('[data-val="grid"]').textContent = this._fmtPower(Math.abs(grid));
    const gridSub = grid > 15 ? "Importando" : grid < -15 ? "Exportando" : "Neutra";
    r.querySelector('[data-sub="grid"]').textContent = gridSub;
    r.querySelector('[data-icon="grid"]').style.color = grid > 15 ? "var(--g-red)" : grid < -15 ? "var(--g-blue)" : "var(--g-muted)";

    const selfPct = Math.max(0, Math.min(100, Math.round((1 - Math.max(0, grid) / Math.max(1, house)) * 100)));
    r.querySelector('[data-val="house"]').textContent = this._fmtPower(house);
    r.querySelector('[data-sub="house"]').textContent = `Autosuf. ${selfPct}%`;

    r.querySelector("[data-sunrise]").textContent = this._fmtTime(sunObj?.attributes?.next_rising);
    r.querySelector("[data-sunset]").textContent = this._fmtTime(sunObj?.attributes?.next_setting);

    for (const [key, eid] of [
      ["tesla", c.tesla_power],
      ["fridge", c.fridge_power],
      ["freezer", c.freezer_power],
      ["pool", c.pool_power],
    ]) {
      const val = this._watts(eid);
      r.querySelector(`[data-pill-val="${key}"]`).textContent = this._fmtPower(val);
      r.querySelector(`[data-pill="${key}"]`).classList.toggle("on", val > 10);
    }
  }
}

customElements.define("everest-solar-3d-card", EverestSolar3DCard);
window.customCards = window.customCards || [];
window.customCards.push({
  type: "everest-solar-3d-card",
  name: "Everest Solar 3D",
  description: "Tarjeta 3D isométrica ligera de flujo solar (0 WebGL)",
});
