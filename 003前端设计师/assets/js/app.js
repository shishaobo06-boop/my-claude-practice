/* ==========================================================================
 * app.js — 看板交互与渲染（依赖 data.js 提供的数据与口径函数）
 *
 * 数据流：state（筛选/排序/视图/主题）→ getFilteredOrders() 切片
 *        → renderAll() 重绘 KPI / 链路 / 三联分析 / 趋势 / 明细表。
 * 所有指标均从当前筛选切片派生，不直接读全局 ORDERS。
 * ========================================================================== */
(function () {
  'use strict';

  /* ==================== 1. 状态管理 ==================== */

  const state = {
    dateField: 'orderDate',
    quickRange: 'all',
    startDate: '',
    endDate: '',
    suppliers: new Set(),
    stages: new Set(),
    risks: new Set(),
    reasons: new Set(),
    keyword: '',
    overdueMin: '', overdueMax: '',
    remainMin: '', remainMax: '',
    dwellMin: '',
    transitMin: '',
    amountMin: '', amountMax: '',
    sortKey: 'overdueDays',
    sortDir: 'desc',
    viewTable: { pipeline: false, buckets: false, reasons: false, suppliers: false, trend: false }
  };

  let lastSlice = [];        // 当前筛选切片（排序、趋势 resize 重绘共用）
  let trendActiveIdx = null; // 趋势图键盘/指针当前点位

  const $ = id => document.getElementById(id);

  function debounce(fn, ms) {
    let timer;
    return (...args) => { clearTimeout(timer); timer = setTimeout(() => fn(...args), ms); };
  }

  function esc(str) {
    return String(str).replace(/[&<>"']/g, c => ({
      '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'
    }[c]));
  }

  function icon(name, cls) {
    return `<svg class="icon ${cls || ''}" aria-hidden="true"><use href="#${name}"></use></svg>`;
  }

  /* ==================== 1.5 登录态（httpOnly cookie 会话，由服务端签发/校验） ==================== */

  function goLogin() {
    location.replace('login.html');
  }

  function showGateError(msg) {
    const gate = $('auth-gate');
    if (!gate) return;
    gate.classList.add('auth-gate--error');
    gate.querySelector('.auth-gate__text').textContent = msg;
  }

  function hideGate() {
    const gate = $('auth-gate');
    if (gate) gate.remove();
  }

  /* ==================== 2. 主题（自动 → 浅色 → 深色 三态循环，PRD 5.11） ==================== */

  const THEME_MODES = ['auto', 'light', 'dark'];
  const THEME_LABELS = { auto: '主题：自动（跟随系统）', light: '主题：浅色', dark: '主题：深色' };
  const THEME_ICONS = { auto: 'icon-contrast', light: 'icon-sun', dark: 'icon-moon' };
  const THEME_STORAGE_KEY = 'fulfillment_theme_mode';
  let themeMode = 'auto';

  try {
    const saved = localStorage.getItem(THEME_STORAGE_KEY);
    if (THEME_MODES.includes(saved)) themeMode = saved;
  } catch (e) { /* localStorage 不可用时静默降级 */ }

  function applyTheme() {
    const prefersDark = window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches;
    const resolved = themeMode === 'auto' ? (prefersDark ? 'dark' : 'light') : themeMode;
    document.documentElement.setAttribute('data-theme', resolved);
    const btn = $('theme-toggle-btn');
    btn.title = THEME_LABELS[themeMode] + '（点击切换）';
    btn.setAttribute('aria-label', btn.title);
    btn.innerHTML = icon(THEME_ICONS[themeMode], 'icon--lg');
  }

  $('theme-toggle-btn').addEventListener('click', () => {
    themeMode = THEME_MODES[(THEME_MODES.indexOf(themeMode) + 1) % THEME_MODES.length];
    try { localStorage.setItem(THEME_STORAGE_KEY, themeMode); } catch (e) { /* 忽略 */ }
    applyTheme();
  });

  if (window.matchMedia) {
    window.matchMedia('(prefers-color-scheme: dark)').addEventListener('change', () => {
      if (themeMode === 'auto') applyTheme();
    });
  }

  /* ==================== 3. 多选下拉 ==================== */

  const MULTI_CONFIGS = {
    suppliers: SUPPLIERS.map(s => ({ value: s, label: s })),
    stages: STAGES.map(s => ({ value: s, label: s })),
    risks: [
      { value: 'IN_TRANSIT', label: '履约中（全部在途）' },
      { value: 'overdue', label: '已超期' },
      { value: 'arrivedLate', label: '到货超期' },
      { value: 'warn', label: '预警' },
      { value: 'ok', label: '正常' },
      { value: 'doneLate', label: '曾超期完成' },
      { value: 'doneOk', label: '已按时完成' }
    ],
    reasons: Object.keys(DELAY_REASONS).map(r => ({ value: r, label: r }))
  };

  function closeAllDropdowns() {
    document.querySelectorAll('[data-multiselect]').forEach(wrap => {
      wrap.querySelector('.ms__menu').hidden = true;
      wrap.querySelector('.ms__trigger').setAttribute('aria-expanded', 'false');
    });
  }

  function syncMultiselectLabels() {
    document.querySelectorAll('[data-multiselect]').forEach(wrap => {
      const key = wrap.dataset.multiselect;
      const set = state[key];
      wrap.querySelector('.ms__label').textContent = set.size === 0 ? '全部' : `已选 ${set.size} 项`;
      wrap.querySelectorAll('input[type="checkbox"]').forEach(cb => {
        cb.checked = set.has(cb.value);
      });
    });
  }

  document.querySelectorAll('[data-multiselect]').forEach(wrap => {
    const key = wrap.dataset.multiselect;
    const trigger = wrap.querySelector('.ms__trigger');
    const menu = wrap.querySelector('.ms__menu');

    menu.innerHTML = MULTI_CONFIGS[key].map(o => `
      <label class="ms__option">
        <input type="checkbox" value="${esc(o.value)}">
        <span>${esc(o.label)}</span>
      </label>
    `).join('');

    trigger.addEventListener('click', e => {
      e.stopPropagation();
      const isOpen = !menu.hidden;
      closeAllDropdowns();
      if (!isOpen) {
        menu.hidden = false;
        trigger.setAttribute('aria-expanded', 'true');
      }
    });

    menu.addEventListener('change', e => {
      if (e.target.type !== 'checkbox') return;
      if (e.target.checked) state[key].add(e.target.value);
      else state[key].delete(e.target.value);
      syncMultiselectLabels();
      renderAll();
    });
  });

  document.addEventListener('click', e => {
    if (!e.target.closest('[data-multiselect]')) closeAllDropdowns();
  });
  document.addEventListener('keydown', e => {
    if (e.key === 'Escape') closeAllDropdowns();
  });

  /* ==================== 4. 筛选逻辑 ==================== */

  function getFilteredOrders() {
    const kw = state.keyword.trim().toLowerCase();
    const qDays = state.quickRange === 'all' ? null : Number(state.quickRange);
    const qStart = qDays ? addDays(TODAY, -(qDays - 1)) : null;
    const cStart = parseDateInput(state.startDate);
    const cEnd = parseDateInput(state.endDate);

    const num = v => (v !== '' ? Number(v) : null);
    const odMin = num(state.overdueMin), odMax = num(state.overdueMax);
    const rmMin = num(state.remainMin), rmMax = num(state.remainMax);
    const dwMin = num(state.dwellMin);
    const trMin = num(state.transitMin);
    const amMin = num(state.amountMin), amMax = num(state.amountMax);

    return ORDERS.filter(o => {
      const d = o[state.dateField];
      if (qStart && (!d || d < qStart || d > TODAY)) return false;
      if (cStart && (!d || d < cStart)) return false;
      if (cEnd && (!d || d > cEnd)) return false;

      if (state.suppliers.size && !state.suppliers.has(o.supplier)) return false;
      if (state.stages.size && !state.stages.has(o._cls.currentStage)) return false;

      if (state.risks.size) {
        const matchInTransit = state.risks.has('IN_TRANSIT') && !o._cls.isCompleted;
        if (!matchInTransit && !state.risks.has(o._cls.risk)) return false;
      }

      if (state.reasons.size && (!o.delayReason || !state.reasons.has(o.delayReason))) return false;

      if (kw) {
        const hay = `${o.orderId} ${o.supplier} ${o.item}`.toLowerCase();
        if (!hay.includes(kw)) return false;
      }

      if (odMin !== null && o._cls.overdueDays < odMin) return false;
      if (odMax !== null && o._cls.overdueDays > odMax) return false;
      if (rmMin !== null && o._cls.remainDays < rmMin) return false;
      if (rmMax !== null && o._cls.remainDays > rmMax) return false;
      // 环节滞留 / 在途时长均只作用于在途订单（PRD 5.2）
      if (dwMin !== null && (o._cls.dwellDays === null || o._cls.dwellDays < dwMin)) return false;
      if (trMin !== null && (o._cls.transitDays === null || o._cls.transitDays < trMin)) return false;
      if (amMin !== null && o.amount < amMin) return false;
      if (amMax !== null && o.amount > amMax) return false;

      return true;
    });
  }

  /* ==================== 5. 渲染辅助 ==================== */

  function renderRiskBadge(risk) {
    const m = RISK_META[risk];
    return `<span class="badge badge--${m.tone}" role="status">${icon(m.icon, 'icon--sm')}<span>${m.label}</span></span>`;
  }

  function buildSparklineSVG(values, toneClass) {
    const w = 88, h = 24, pad = 2;
    const max = Math.max(...values, 1);
    const min = Math.min(...values, 0);
    const span = Math.max(max - min, 1);
    const pts = values.map((v, i) => {
      const x = pad + (i / Math.max(values.length - 1, 1)) * (w - pad * 2);
      const y = h - pad - ((v - min) / span) * (h - pad * 2);
      return `${x.toFixed(1)},${y.toFixed(1)}`;
    }).join(' ');
    return `<svg width="${w}" height="${h}" viewBox="0 0 ${w} ${h}" class="spark ${toneClass}" aria-hidden="true">
      <polyline fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" points="${pts}"/>
    </svg>`;
  }

  function niceMax(val) {
    if (val <= 5) return 5;
    const pow = Math.pow(10, Math.floor(Math.log10(val)));
    const norm = val / pow;
    let nice = 10;
    if (norm <= 1.5) nice = 1.5;
    else if (norm <= 2) nice = 2;
    else if (norm <= 3) nice = 3;
    else if (norm <= 5) nice = 5;
    else if (norm <= 8) nice = 8;
    return Math.ceil(nice * pow);
  }

  /* ==================== 6. KPI 行（PRD 5.3） ==================== */

  function renderKPIs(filtered) {
    const inTransit = filtered.filter(o => !o._cls.isCompleted);
    const overdueOrders = filtered.filter(o => o._cls.isInTransitOverdue);
    const warnOrders = filtered.filter(o => o._cls.risk === 'warn');
    const warnDueSoon = warnOrders.filter(o => ['备货中', '待发货'].includes(o._cls.currentStage) && o._cls.remainDays <= 2);
    const completed = filtered.filter(o => o._cls.isCompleted);
    const doneOk = completed.filter(o => o._cls.risk === 'doneOk');
    const doneLate = completed.filter(o => o._cls.risk === 'doneLate');

    const overdueRate = inTransit.length ? ((overdueOrders.length / inTransit.length) * 100).toFixed(1) : '0.0';
    const avgOverdue = overdueOrders.length ? (overdueOrders.reduce((s, o) => s + o._cls.overdueDays, 0) / overdueOrders.length).toFixed(1) : '0.0';
    const maxOverdue = overdueOrders.length ? Math.max(...overdueOrders.map(o => o._cls.overdueDays)) : 0;

    // 12 周迷你趋势线 & 较 7 天前增减（与趋势图共用 isOverdueAtDate 口径）
    const weeksOverdue = [];
    const weeksInTransit = [];
    for (let w = 11; w >= 0; w--) {
      const dt = addDays(TODAY, -w * 7);
      weeksOverdue.push(filtered.filter(o => isOverdueAtDate(o, dt)).length);
      weeksInTransit.push(filtered.filter(o => o.acceptDate <= dt && (!o.completedTs || o.completedTs > dt)).length);
    }
    const dt7 = addDays(TODAY, -7);
    const overdue7 = filtered.filter(o => isOverdueAtDate(o, dt7)).length;
    const overdueDelta = overdueOrders.length - overdue7;
    const inTransit7 = filtered.filter(o => o.acceptDate <= dt7 && (!o.completedTs || o.completedTs > dt7)).length;
    const inTransitDelta = inTransit.length - inTransit7;

    // 按时率徽章分档：≥95% 绿 / ≥90% 黄 / <90% 红
    const onTimeRateNum = completed.length ? (doneOk.length / completed.length) * 100 : null;
    const onTimeTone = onTimeRateNum === null ? 'neutral' : onTimeRateNum >= 95 ? 'green' : onTimeRateNum >= 90 ? 'amber' : 'danger';

    const avgCycleAll = completed.length ? (completed.reduce((s, o) => s + o._cls.cycleDays, 0) / completed.length).toFixed(1) : '—';
    const avgCycleOk = doneOk.length ? (doneOk.reduce((s, o) => s + o._cls.cycleDays, 0) / doneOk.length).toFixed(1) : '—';
    const avgCycleLate = doneLate.length ? (doneLate.reduce((s, o) => s + o._cls.cycleDays, 0) / doneLate.length).toFixed(1) : '—';

    // 当前最大卡点：误期数最多的环节，并列时取预警数多者
    let bottleneck = '无', bottleneckLate = 0, bottleneckWarn = 0;
    IN_TRANSIT_STAGES.forEach(st => {
      const stOrders = inTransit.filter(o => o._cls.currentStage === st);
      const l = stOrders.filter(o => o._cls.isInTransitOverdue).length;
      const w = stOrders.filter(o => o._cls.risk === 'warn').length;
      if (l > bottleneckLate || (l === bottleneckLate && l > 0 && w > bottleneckWarn)) {
        bottleneck = st; bottleneckLate = l; bottleneckWarn = w;
      }
    });

    const odDeltaCls = overdueDelta > 0 ? 'delta--up' : overdueDelta < 0 ? 'delta--down' : 'delta--flat';
    const odDeltaStr = `${overdueDelta > 0 ? '+' : ''}${overdueDelta} 较7天前`;
    const itDeltaStr = `${inTransitDelta > 0 ? '+' : ''}${inTransitDelta} 较7天前`;

    $('kpi-row').innerHTML = `
      <article class="kpi-card kpi-card--main">
        <header class="kpi-card__head">
          <h3 class="kpi-card__title">超期订单（在途）</h3>
          <span class="badge badge--danger">超期率 ${overdueRate}%</span>
        </header>
        <div class="kpi-card__body">
          <span class="kpi-value tone-danger">${overdueOrders.length}</span>
          ${buildSparklineSVG(weeksOverdue, 'tone-danger')}
        </div>
        <p class="kpi-card__foot">平均超期 ${avgOverdue} 天 · 最长 ${maxOverdue} 天<br>
          <span class="delta ${odDeltaCls}">${odDeltaStr}</span></p>
      </article>

      <article class="kpi-card">
        <header class="kpi-card__head">
          <h3 class="kpi-card__title">风险预警订单</h3>
          <span class="tone-amber">${icon('icon-warning')}</span>
        </header>
        <div class="kpi-card__body"><span class="kpi-value tone-amber">${warnOrders.length}</span></div>
        <p class="kpi-card__foot">其中临期 ≤ 2 天：${warnDueSoon.length} 单</p>
      </article>

      <article class="kpi-card">
        <header class="kpi-card__head">
          <h3 class="kpi-card__title">履约中订单</h3>
          <span class="tone-primary">${icon('icon-truck')}</span>
        </header>
        <div class="kpi-card__body">
          <span class="kpi-value tone-neutral">${inTransit.length}</span>
          ${buildSparklineSVG(weeksInTransit, 'tone-primary')}
        </div>
        <p class="kpi-card__foot"><span class="delta delta--flat">${itDeltaStr}</span></p>
      </article>

      <article class="kpi-card">
        <header class="kpi-card__head">
          <h3 class="kpi-card__title">已完成订单</h3>
          <span class="badge badge--${onTimeTone}">按时 ${onTimeRateNum === null ? '—' : onTimeRateNum.toFixed(1) + '%'}</span>
        </header>
        <div class="kpi-card__body"><span class="kpi-value tone-neutral">${completed.length}</span></div>
        <p class="kpi-card__foot">按时 ${doneOk.length} · 曾超期 ${doneLate.length}</p>
      </article>

      <article class="kpi-card">
        <header class="kpi-card__head">
          <h3 class="kpi-card__title">平均履约周期</h3>
          <span class="tone-neutral">${icon('icon-clock')}</span>
        </header>
        <div class="kpi-card__body">
          <span class="kpi-value tone-neutral">${avgCycleAll}<span class="kpi-value__unit"> 天</span></span>
        </div>
        <p class="kpi-card__foot">按时 ${avgCycleOk} 天 / 曾超期 ${avgCycleLate} 天</p>
      </article>

      <article class="kpi-card">
        <header class="kpi-card__head">
          <h3 class="kpi-card__title">当前最大卡点</h3>
          ${bottleneck === '无' ? '' : '<span class="badge badge--orange">卡点</span>'}
        </header>
        <div class="kpi-card__body"><span class="kpi-value--text tone-neutral">${bottleneck}</span></div>
        <p class="kpi-card__foot">${bottleneck === '无' ? '在途链路无阻塞' : `误期 ${bottleneckLate} 单 · 预警 ${bottleneckWarn} 单`}</p>
      </article>
    `;
  }

  /* ==================== 7. 履约链路 · 各环节订单分布（PRD 5.4） ==================== */

  function renderPipeline(filtered) {
    const container = $('pipeline-body');
    const completedAll = filtered.filter(o => o._cls.isCompleted);
    const avgCycle = completedAll.length ? (completedAll.reduce((s, o) => s + o._cls.cycleDays, 0) / completedAll.length).toFixed(1) : '—';

    const rows = STAGES.map(stage => {
      const list = filtered.filter(o => o._cls.currentStage === stage);
      const late = list.filter(o => o._cls.isLate).length;
      return {
        stage,
        total: list.length,
        ok: list.length - late,
        late,
        avgText: stage === '已完成' ? `履约周期均值 ${avgCycle} 天` : `滞留均值 ${STAGE_AVG[stage]} 天`
      };
    });

    if (state.viewTable.pipeline) {
      container.innerHTML = `
        <div class="table-wrap" style="max-height:none">
          <table class="data-table">
            <thead><tr><th>环节</th><th class="num">订单数</th><th class="num">未误期</th><th class="num">其中超期/误期</th><th>历史均值</th></tr></thead>
            <tbody>
              ${rows.map(r => `<tr>
                <td>${r.stage}</td>
                <td class="num">${r.total}</td>
                <td class="num">${r.ok}</td>
                <td class="num due--late">${r.late}</td>
                <td>${r.avgText}</td>
              </tr>`).join('')}
            </tbody>
          </table>
        </div>`;
      return;
    }

    const maxTotal = Math.max(...rows.map(r => r.total), 1);
    container.innerHTML = `<div class="pipeline">
      ${rows.map(r => {
        const isSelected = state.stages.has(r.stage);
        const okPct = (r.ok / maxTotal) * 100;
        const latePct = (r.late / maxTotal) * 100;
        return `
          <div role="button" tabindex="0" class="pipeline__row" data-stage-filter="${esc(r.stage)}"
               aria-pressed="${isSelected}"
               title="${esc(r.stage)}：未误期 ${r.ok} 单 / 超期 ${r.late} 单 / ${esc(r.avgText)}（点击按该环节筛选）">
            <div class="pipeline__label">
              <span class="pipeline__stage">${r.stage}</span>
              <span class="pipeline__avg">${r.avgText}</span>
            </div>
            <div class="pipeline__track">
              ${r.ok > 0 ? `<div class="pipeline__bar pipeline__bar--ok" style="width:${okPct}%">${okPct > 7 ? r.ok : ''}</div>` : ''}
              ${r.late > 0 ? `<div class="pipeline__bar pipeline__bar--late" style="width:${latePct}%">${latePct > 7 ? r.late : ''}</div>` : ''}
            </div>
            <span class="pipeline__count num">${r.total}</span>
          </div>`;
      }).join('')}
    </div>`;

    container.querySelectorAll('.pipeline__row').forEach(el => {
      const toggle = () => {
        const st = el.dataset.stageFilter;
        if (state.stages.has(st)) state.stages.delete(st);
        else { state.stages.clear(); state.stages.add(st); }
        syncMultiselectLabels();
        renderAll();
      };
      el.addEventListener('click', toggle);
      el.addEventListener('keydown', e => {
        if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); toggle(); }
      });
    });
  }

  /* ==================== 8. 三联分析卡（PRD 5.5 / 5.6 / 5.7） ==================== */

  function renderBuckets(filtered) {
    const el = $('buckets-body');
    const overdueList = filtered.filter(o => o._cls.isInTransitOverdue);

    if (!overdueList.length) {
      el.innerHTML = '<p class="empty">当前切片无进行中超期订单</p>';
      return;
    }

    const defs = [
      { label: '1–3 天', min: 1, max: 3, color: 'var(--bucket-1)' },
      { label: '4–7 天', min: 4, max: 7, color: 'var(--bucket-2)' },
      { label: '8–15 天', min: 8, max: 15, color: 'var(--bucket-3)' },
      { label: '>15 天', min: 16, max: Infinity, color: 'var(--bucket-4)' }
    ];
    const counts = defs.map(d => ({
      ...d,
      count: overdueList.filter(o => o._cls.overdueDays >= d.min && o._cls.overdueDays <= d.max).length
    }));

    if (state.viewTable.buckets) {
      el.innerHTML = `<table class="data-table">
        <thead><tr><th>超期时长</th><th class="num">订单数</th><th class="num">占比</th></tr></thead>
        <tbody>${counts.map(c => `<tr>
          <td>${c.label}</td><td class="num">${c.count}</td>
          <td class="num">${((c.count / overdueList.length) * 100).toFixed(0)}%</td>
        </tr>`).join('')}</tbody>
      </table>`;
      return;
    }

    const maxC = Math.max(...counts.map(c => c.count), 1);
    el.innerHTML = `<div class="bars">
      ${counts.map(c => `
        <div class="bars__row">
          <span class="bars__label">${c.label}</span>
          <div class="bars__track"><div class="bars__fill" style="width:${(c.count / maxC) * 100}%;background:${c.color}"></div></div>
          <span class="bars__value">${c.count}（${((c.count / overdueList.length) * 100).toFixed(0)}%）</span>
        </div>`).join('')}
    </div>`;
  }

  function renderReasons(filtered) {
    const el = $('reasons-body');
    const lateList = filtered.filter(o => o._cls.isLate);

    if (!lateList.length) {
      el.innerHTML = '<p class="empty">当前切片无误期订单</p>';
      return;
    }

    const map = {};
    Object.keys(DELAY_REASONS).forEach(r => { map[r] = 0; });
    lateList.forEach(o => { if (o.delayReason) map[o.delayReason] = (map[o.delayReason] || 0) + 1; });
    const rows = Object.entries(map).map(([reason, count]) => ({ reason, count })).sort((a, b) => b.count - a.count);

    if (state.viewTable.reasons) {
      el.innerHTML = `<table class="data-table">
        <thead><tr><th>延迟原因</th><th class="num">误期单数</th></tr></thead>
        <tbody>${rows.map(r => `<tr><td>${r.reason}</td><td class="num">${r.count}</td></tr>`).join('')}</tbody>
      </table>`;
      return;
    }

    const maxR = Math.max(...rows.map(r => r.count), 1);
    el.innerHTML = `<div class="bars">
      ${rows.map(r => `
        <div class="bars__row bars__row--wide-label">
          <span class="bars__label" title="${esc(r.reason)}">${esc(r.reason)}</span>
          <div class="bars__track bars__track--thin"><div class="bars__fill" style="width:${(r.count / maxR) * 100}%;background:var(--chart-late);opacity:${r.count ? 0.45 + 0.55 * (r.count / maxR) : 0.2}"></div></div>
          <span class="bars__value">${r.count}</span>
        </div>`).join('')}
    </div>`;
  }

  function renderSuppliers(filtered) {
    const el = $('suppliers-body');
    const rows = SUPPLIERS.map(s => {
      const list = filtered.filter(o => o.supplier === s);
      const done = list.filter(o => o._cls.isCompleted);
      const ok = done.filter(o => o._cls.risk === 'doneOk').length;
      const inTransitLate = list.filter(o => o._cls.isInTransitOverdue).length;
      return { supplier: s, n: done.length, rate: done.length ? (ok / done.length) * 100 : null, inTransitLate };
    }).sort((a, b) => {
      if (a.rate === null && b.rate === null) return 0;
      if (a.rate === null) return 1;
      if (b.rate === null) return -1;
      return a.rate - b.rate; // 最差排在前
    });

    if (state.viewTable.suppliers) {
      el.innerHTML = `<div class="table-wrap" style="max-height:264px">
        <table class="data-table">
          <thead><tr><th>供应商</th><th class="num">按时率</th><th class="num">样本 n</th><th class="num">在途误期</th></tr></thead>
          <tbody>${rows.map(r => `<tr>
            <td>${r.supplier}</td>
            <td class="num">${r.rate !== null ? r.rate.toFixed(0) + '%' : '样本不足'}</td>
            <td class="num">${r.n}</td>
            <td class="num">${r.inTransitLate}</td>
          </tr>`).join('')}</tbody>
        </table>
      </div>`;
      return;
    }

    el.innerHTML = `<div class="sup-list">
      ${rows.map(r => {
        const isSel = state.suppliers.has(r.supplier);
        const fillCls = r.rate === null ? 'sup-row__fill--none'
          : r.rate >= 95 ? 'sup-row__fill--green'
          : r.rate >= 90 ? 'sup-row__fill--amber'
          : 'sup-row__fill--danger';
        const toneCls = r.rate === null ? '' : r.rate >= 95 ? 'tone-green' : r.rate >= 90 ? 'tone-amber' : 'tone-danger';
        const statText = r.rate !== null ? `${r.rate.toFixed(0)}% <span class="n">n=${r.n}</span>` : `<span class="n">样本不足 n=0</span>`;
        return `
          <div role="button" tabindex="0" class="sup-row" data-sup-filter="${esc(r.supplier)}" aria-pressed="${isSel}"
               title="${esc(r.supplier)}（点击按该供应商筛选）">
            <div class="sup-row__top">
              <span class="sup-row__name">${esc(r.supplier)}</span>
              <span class="sup-row__stat ${toneCls}">${statText} · 误期 ${r.inTransitLate}</span>
            </div>
            <div class="sup-row__track"><div class="sup-row__fill ${fillCls}" style="width:${r.rate !== null ? r.rate : 0}%"></div></div>
          </div>`;
      }).join('')}
    </div>`;

    el.querySelectorAll('.sup-row').forEach(row => {
      const toggle = () => {
        const s = row.dataset.supFilter;
        if (state.suppliers.has(s)) state.suppliers.delete(s);
        else { state.suppliers.clear(); state.suppliers.add(s); }
        syncMultiselectLabels();
        renderAll();
      };
      row.addEventListener('click', toggle);
      row.addEventListener('keydown', e => {
        if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); toggle(); }
      });
    });
  }

  /* ==================== 9. 超期订单数趋势（PRD 5.8，日/周自适应） ==================== */

  function renderTrend(filtered) {
    const container = $('trend-body');
    const titleEl = $('trend-title');
    const useDaily = ['7', '30', '90'].includes(state.quickRange);
    const points = [];

    if (useDaily) {
      const days = Number(state.quickRange);
      titleEl.textContent = `超期订单数趋势（按日 · 近${days}天）`;
      for (let i = days - 1; i >= 0; i--) {
        const dt = addDays(TODAY, -i);
        points.push({ label: fmtDate(dt).slice(5), fullDate: fmtDate(dt), count: filtered.filter(o => isOverdueAtDate(o, dt)).length });
      }
    } else {
      titleEl.textContent = '超期订单数趋势（按周 · 近26周）';
      for (let w = 25; w >= 0; w--) {
        const dt = addDays(TODAY, -w * 7);
        points.push({ label: fmtDate(dt).slice(5), fullDate: fmtDate(dt), count: filtered.filter(o => isOverdueAtDate(o, dt)).length });
      }
    }

    $('trend-latest').textContent = `最新：${points[points.length - 1].count} 单`;

    if (state.viewTable.trend) {
      container.innerHTML = `<div class="table-wrap" style="max-height:260px">
        <table class="data-table">
          <thead><tr><th>日期</th><th class="num">仍处超期订单数</th></tr></thead>
          <tbody>${points.slice().reverse().map(p => `<tr><td>${p.fullDate}</td><td class="num">${p.count}</td></tr>`).join('')}</tbody>
        </table>
      </div>`;
      return;
    }

    const w = Math.max(container.clientWidth || 960, 480);
    const h = 220;
    const padL = 40, padR = 44, padT = 20, padB = 28;
    const plotW = w - padL - padR;
    const plotH = h - padT - padB;
    const maxVal = niceMax(Math.max(...points.map(p => p.count), 1));
    const showDots = points.length <= 31;

    const coords = points.map((p, i) => ({
      x: padL + (i / Math.max(points.length - 1, 1)) * plotW,
      y: padT + plotH - (p.count / maxVal) * plotH,
      ...p
    }));

    const linePath = coords.map((c, i) => `${i === 0 ? 'M' : 'L'}${c.x.toFixed(1)},${c.y.toFixed(1)}`).join(' ');
    const areaPath = `${linePath} L${coords[coords.length - 1].x.toFixed(1)},${(padT + plotH).toFixed(1)} L${coords[0].x.toFixed(1)},${(padT + plotH).toFixed(1)} Z`;
    const yTicks = [0, 0.25, 0.5, 0.75, 1].map(t => Math.round(t * maxVal));
    const xStep = Math.max(1, Math.floor(points.length / 6));
    const last = coords[coords.length - 1];

    container.innerHTML = `
      <div tabindex="0" id="trend-chart-wrap" class="trend-wrap" role="img"
           aria-label="超期订单数趋势图，共 ${points.length} 个数据点，最新值 ${last.count} 单。使用左右方向键逐点查看">
        <svg height="${h}" viewBox="0 0 ${w} ${h}" class="trend-svg">
          ${yTicks.map(v => {
            const y = padT + plotH - (v / maxVal) * plotH;
            return `<line x1="${padL}" y1="${y}" x2="${w - padR}" y2="${y}" class="trend-grid"/>
                    <text x="${padL - 8}" y="${y + 4}" text-anchor="end" class="trend-axis">${v}</text>`;
          }).join('')}
          ${coords.filter((_, i) => i % xStep === 0 || i === coords.length - 1).map(c =>
            `<text x="${c.x}" y="${h - 6}" text-anchor="middle" class="trend-axis">${c.label}</text>`
          ).join('')}
          <path d="${areaPath}" class="trend-area"/>
          <path d="${linePath}" class="trend-line"/>
          ${showDots ? coords.map(c => `<circle cx="${c.x}" cy="${c.y}" r="3" class="trend-dot"/>`).join('') : ''}
          <text x="${Math.min(last.x + 8, w - 4)}" y="${last.y + 4}" class="trend-end">${last.count}</text>
          <line id="trend-crosshair" x1="0" y1="${padT}" x2="0" y2="${padT + plotH}" class="trend-crosshair" hidden/>
          <circle id="trend-active-dot" cx="0" cy="0" r="4.5" class="trend-active-dot" hidden/>
        </svg>
        <div id="trend-tooltip" class="trend-tooltip" hidden></div>
      </div>`;

    const wrap = $('trend-chart-wrap');
    const crosshair = $('trend-crosshair');
    const activeDot = $('trend-active-dot');
    const tooltip = $('trend-tooltip');

    function showPoint(idx) {
      if (idx < 0 || idx >= coords.length) return;
      trendActiveIdx = idx;
      const pt = coords[idx];
      crosshair.setAttribute('x1', pt.x);
      crosshair.setAttribute('x2', pt.x);
      crosshair.hidden = false;
      activeDot.setAttribute('cx', pt.x);
      activeDot.setAttribute('cy', pt.y);
      activeDot.hidden = false;
      tooltip.textContent = `${pt.fullDate}：${pt.count} 单`;
      tooltip.style.left = `${Math.min(Math.max(pt.x - 50, 8), w - 140)}px`;
      tooltip.hidden = false;
    }

    wrap.addEventListener('mousemove', e => {
      const rect = wrap.getBoundingClientRect();
      const mx = ((e.clientX - rect.left) / rect.width) * w;
      let best = 0, bestDist = Infinity;
      coords.forEach((c, i) => {
        const d = Math.abs(c.x - mx);
        if (d < bestDist) { bestDist = d; best = i; }
      });
      showPoint(best);
    });

    wrap.addEventListener('mouseleave', () => {
      crosshair.hidden = true;
      activeDot.hidden = true;
      tooltip.hidden = true;
    });

    wrap.addEventListener('keydown', e => {
      if (e.key === 'ArrowLeft') {
        e.preventDefault();
        showPoint(trendActiveIdx === null ? coords.length - 1 : Math.max(0, trendActiveIdx - 1));
      } else if (e.key === 'ArrowRight') {
        e.preventDefault();
        showPoint(trendActiveIdx === null ? 0 : Math.min(coords.length - 1, trendActiveIdx + 1));
      }
    });
  }

  /* ==================== 10. 订单履约明细表（PRD 5.9，12 列全列排序） ==================== */

  const COLUMNS = [
    { key: 'orderId', label: '订单号', type: 'text' },
    { key: 'supplier', label: '供应商', type: 'text' },
    { key: 'item', label: '商品', type: 'text' },
    { key: 'amount', label: '金额', type: 'num' },
    { key: 'orderDate', label: '下单日', type: 'date' },
    { key: 'acceptDate', label: '接单日', type: 'date' },
    { key: 'plannedArrivalDate', label: '计划到货', type: 'date' },
    { key: 'overdueDays', label: '超期/剩余', type: 'num' },
    { key: 'currentStage', label: '当前环节', type: 'text' },
    { key: 'dwellDays', label: '环节滞留', type: 'num' },
    { key: 'risk', label: '风险', type: 'text' },
    { key: 'delayReason', label: '延迟原因', type: 'text' }
  ];

  function getSortValue(o, key) {
    switch (key) {
      case 'orderId': return o.orderId;
      case 'supplier': return o.supplier;
      case 'item': return o.item;
      case 'amount': return o.amount;
      case 'orderDate': return o.orderDate.getTime();
      case 'acceptDate': return o.acceptDate.getTime();
      case 'plannedArrivalDate': return o.plannedArrivalDate.getTime();
      case 'overdueDays':
        // 排序语义：误期单按超期天数在前，在途未超期按剩余天数（越近越前），按时完成单垫底
        if (o._cls.isLate) return 1e6 + o._cls.overdueDays;
        if (!o._cls.isCompleted) return -o._cls.remainDays;
        return -1e6;
      case 'currentStage': return STAGES.indexOf(o._cls.currentStage);
      case 'dwellDays': return o._cls.dwellDays === null ? -1 : o._cls.dwellDays;
      case 'risk': return o._cls.risk;
      case 'delayReason': return o.delayReason || '';
      default: return 0;
    }
  }

  function renderTable(filtered) {
    const thead = $('orders-thead');
    const tbody = $('orders-tbody');
    $('table-summary').textContent = `当前筛选命中 ${filtered.length} 单 · 默认按超期天数降序，点击列头切换排序，点击行查看履约详情`;

    thead.innerHTML = `<tr>
      ${COLUMNS.map(col => {
        const isActive = state.sortKey === col.key;
        const ariaSort = isActive ? (state.sortDir === 'asc' ? 'ascending' : 'descending') : 'none';
        const arrow = isActive ? (state.sortDir === 'asc' ? '↑' : '↓') : '';
        return `<th scope="col" aria-sort="${ariaSort}" class="${col.type === 'num' ? 'num' : ''}">
          <button type="button" class="sort-btn" data-sort-key="${col.key}" data-sort-type="${col.type}"
                  aria-sort-active="${isActive}" title="按${col.label}排序">
            <span>${col.label}</span><span aria-hidden="true">${arrow}</span>
          </button>
        </th>`;
      }).join('')}
    </tr>`;

    thead.querySelectorAll('.sort-btn').forEach(btn => {
      btn.addEventListener('click', () => {
        const k = btn.dataset.sortKey;
        if (state.sortKey === k) {
          state.sortDir = state.sortDir === 'asc' ? 'desc' : 'asc';
        } else {
          state.sortKey = k;
          state.sortDir = btn.dataset.sortType === 'text' ? 'asc' : 'desc';
        }
        renderTable(lastSlice);
      });
    });

    if (!filtered.length) {
      tbody.innerHTML = '<tr><td colspan="12"><p class="empty">当前筛选无订单</p></td></tr>';
      return;
    }

    const sorted = filtered.slice().sort((a, b) => {
      const va = getSortValue(a, state.sortKey);
      const vb = getSortValue(b, state.sortKey);
      const cmp = typeof va === 'string' ? va.localeCompare(vb, 'zh-CN') : va - vb;
      return state.sortDir === 'asc' ? cmp : -cmp;
    });

    tbody.innerHTML = sorted.map(o => {
      let dueCell;
      if (o._cls.isInTransitOverdue) {
        dueCell = `<span class="due--late">+${o._cls.overdueDays} 天</span>`;
      } else if (o._cls.risk === 'doneLate') {
        dueCell = `<span class="due--done-late">晚 ${o._cls.overdueDays} 天</span>`;
      } else if (o._cls.isCompleted) {
        dueCell = '<span class="due--ontime">按时</span>';
      } else {
        dueCell = `<span class="due--remain">剩 ${o._cls.remainDays} 天</span>`;
      }
      const dwellText = o._cls.dwellDays === null ? '—' : (o._cls.dwellDays === 0 ? '今日' : `${o._cls.dwellDays} 天`);

      return `<tr tabindex="0" class="order-row" data-order-id="${esc(o.orderId)}">
        <td class="cell-order-id">${o.orderId}</td>
        <td>${esc(o.supplier)}</td>
        <td class="cell-item" title="${esc(o.item)}">${esc(o.item)}</td>
        <td class="num">${fmtRMB(o.amount)}</td>
        <td>${fmtDate(o.orderDate)}</td>
        <td>${fmtDate(o.acceptDate)}</td>
        <td>${fmtDate(o.plannedArrivalDate)}</td>
        <td class="num">${dueCell}</td>
        <td>${o._cls.currentStage}</td>
        <td class="num">${dwellText}</td>
        <td>${renderRiskBadge(o._cls.risk)}</td>
        <td>${esc(o.delayReason || '—')}</td>
      </tr>`;
    }).join('');

    tbody.querySelectorAll('.order-row').forEach(row => {
      row.addEventListener('click', () => openOrderModal(row.dataset.orderId, row));
      row.addEventListener('keydown', e => {
        if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); openOrderModal(row.dataset.orderId, row); }
      });
    });
  }

  /* ==================== 11. 订单履约详情弹窗（PRD 5.10） ==================== */

  const dialog = $('order-detail-dialog');
  let lastTriggerEl = null;

  function openOrderModal(orderId, triggerEl) {
    const o = ORDERS.find(x => x.orderId === orderId);
    if (!o) return;
    lastTriggerEl = triggerEl || document.activeElement;

    $('modal-order-id').textContent = o.orderId;
    $('modal-order-badge').innerHTML = renderRiskBadge(o._cls.risk);

    const infoItems = [
      ['供应商', esc(o.supplier)],
      ['商品', esc(o.item)],
      ['订单金额', fmtRMB(o.amount)],
      ['当前环节', o._cls.currentStage],
      ['下单日', fmtDate(o.orderDate)],
      ['接单日', fmtDate(o.acceptDate)],
      ['计划到货日', fmtDate(o.plannedArrivalDate)],
      ['实际到货日', fmtDate(o.actualArrivalDate)],
      ['超期天数', o._cls.isLate ? `+${o._cls.overdueDays} 天` : '未超期'],
      ['环节滞留', o._cls.dwellDays === null ? '已完成' : `${o._cls.dwellDays} 天（均值 ${STAGE_AVG[o._cls.currentStage]} 天）`],
      ['在途时长', o._cls.transitDays === null ? '—' : `${o._cls.transitDays} 天`],
      ['延迟原因', esc(o.delayReason || '—')]
    ];

    const timelineHtml = o.stageHistory.map((h, idx) => {
      const isLast = idx === o.stageHistory.length - 1;
      const nextTs = isLast ? (o._cls.isCompleted ? o.completedTs : TODAY) : o.stageHistory[idx + 1].ts;
      const dur = Math.max(0, diffDays(nextTs, h.ts));
      const isLateNode = !o._cls.isCompleted && isLast && o._cls.isInTransitOverdue;
      const extra = (!o._cls.isCompleted && isLast)
        ? `当前环节 · 已滞留 ${dur} 天（均值 ${STAGE_AVG[h.stage]} 天）`
        : (isLast && o._cls.isCompleted ? '订单完结' : `耗时 ${dur} 天`);
      return `<div class="timeline__item">
        <div class="timeline__rail">
          <span class="timeline__dot ${isLateNode ? 'timeline__dot--late' : isLast ? 'timeline__dot--active' : ''}"></span>
          ${!isLast ? '<span class="timeline__line"></span>' : ''}
        </div>
        <div class="timeline__content">
          <span class="timeline__stage">${h.stage} <span class="timeline__extra">${extra}</span></span>
          <span class="timeline__date">${fmtDate(h.ts)}</span>
        </div>
      </div>`;
    }).join('');

    const overdueCallout = o._cls.risk === 'overdue'
      ? `<div class="callout callout--danger">计划到货日（${fmtDate(o.plannedArrivalDate)}）已过，已超期 ${o._cls.overdueDays} 天，货尚未到。</div>`
      : '';

    let adviceCls = 'advice--neutral', adviceTitle = '状态说明';
    let adviceText = '当前履约节奏正常，按计划推进即可。';
    if (o._cls.isLate && o.delayReason) {
      adviceCls = 'advice--danger';
      adviceTitle = `延迟原因：${o.delayReason}`;
      adviceText = `建议动作：${DELAY_REASONS[o.delayReason].action}`;
    } else if (o._cls.isLate) {
      adviceCls = 'advice--danger';
      adviceTitle = '延迟原因待归因';
      adviceText = '该订单已误期但尚未登记延迟原因，请履约专员尽快核实归因，以便给出针对性跟进动作。';
    } else if (o._cls.risk === 'warn') {
      adviceCls = 'advice--amber';
      adviceTitle = '预警跟进提示';
      adviceText = `订单临近计划到货日或当前环节滞留超过均值（均值 ${STAGE_AVG[o._cls.currentStage]} 天），建议提前向供应商确认进度，防止转为超期。`;
    }

    const cycleSummary = o._cls.isCompleted
      ? `<p class="advice__cycle">履约周期总结：下单 → 完成全程 ${diffDays(o.completedTs, o.orderDate)} 天，接单 → 实际到货 ${o._cls.cycleDays} 天。</p>`
      : '';

    $('modal-order-body').innerHTML = `
      <div class="info-grid">
        ${infoItems.map(([k, v]) => `
          <div class="info-item">
            <span class="info-item__key">${k}</span>
            <span class="info-item__val">${v}</span>
          </div>`).join('')}
      </div>
      <section>
        <div class="card__header" style="margin-bottom:8px">
          <h3 class="card__title">履约时间轴</h3>
          <span class="card__note">计划到货参考：${fmtDate(o.plannedArrivalDate)}</span>
        </div>
        <div class="timeline">${timelineHtml}</div>
        ${overdueCallout ? `<div style="margin-top:8px">${overdueCallout}</div>` : ''}
      </section>
      <div class="advice ${adviceCls}">
        <h4 class="advice__title">${adviceTitle}</h4>
        <p class="advice__text">${adviceText}</p>
        ${cycleSummary}
      </div>`;

    dialog.showModal();
  }

  function closeOrderModal() {
    dialog.close();
    if (lastTriggerEl && typeof lastTriggerEl.focus === 'function') lastTriggerEl.focus();
  }

  $('modal-close-x').addEventListener('click', closeOrderModal);
  $('modal-close-btn').addEventListener('click', closeOrderModal);
  dialog.addEventListener('click', e => { if (e.target === dialog) closeOrderModal(); });
  dialog.addEventListener('cancel', () => {
    if (lastTriggerEl && typeof lastTriggerEl.focus === 'function') setTimeout(() => lastTriggerEl.focus(), 0);
  });

  /* ==================== 12. 全页渲染与事件绑定 ==================== */

  let dataSourceLabel = '内置模拟数据';

  function renderAll() {
    lastSlice = getFilteredOrders();
    $('as-of-date').textContent = fmtDate(TODAY);
    $('page-subtitle').textContent =
      `以供应商接单后的履约交付进展为主线 · 数据源：${dataSourceLabel} · 覆盖 ${SUPPLIERS.length} 家供应商 · 当前命中 ${lastSlice.length} 单`;
    renderKPIs(lastSlice);
    renderPipeline(lastSlice);
    renderBuckets(lastSlice);
    renderReasons(lastSlice);
    renderSuppliers(lastSlice);
    renderTrend(lastSlice);
    renderTable(lastSlice);
  }

  // 常用筛选
  $('filter-date-field').addEventListener('change', e => {
    state.dateField = e.target.value;
    renderAll();
  });

  document.querySelectorAll('.seg__btn').forEach(btn => {
    btn.addEventListener('click', () => {
      state.quickRange = btn.dataset.range;
      document.querySelectorAll('.seg__btn').forEach(b => {
        b.setAttribute('aria-pressed', String(b === btn));
      });
      renderAll();
    });
  });

  $('filter-start-date').addEventListener('change', e => { state.startDate = e.target.value; renderAll(); });
  $('filter-end-date').addEventListener('change', e => { state.endDate = e.target.value; renderAll(); });

  $('filter-keyword').addEventListener('input', debounce(e => {
    state.keyword = e.target.value;
    renderAll();
  }, 250));

  // 高级筛选数值输入（200ms 防抖）
  const numBindings = [
    ['filter-overdue-min', 'overdueMin'],
    ['filter-overdue-max', 'overdueMax'],
    ['filter-remain-min', 'remainMin'],
    ['filter-remain-max', 'remainMax'],
    ['filter-dwell-min', 'dwellMin'],
    ['filter-transit-min', 'transitMin'],
    ['filter-amount-min', 'amountMin'],
    ['filter-amount-max', 'amountMax']
  ];
  numBindings.forEach(([id, key]) => {
    $(id).addEventListener('input', debounce(e => {
      state[key] = e.target.value;
      renderAll();
    }, 200));
  });

  // 重置筛选
  $('reset-filters-btn').addEventListener('click', () => {
    Object.assign(state, {
      dateField: 'orderDate', quickRange: 'all', startDate: '', endDate: '',
      keyword: '', overdueMin: '', overdueMax: '', remainMin: '', remainMax: '',
      dwellMin: '', transitMin: '', amountMin: '', amountMax: ''
    });
    state.suppliers.clear(); state.stages.clear(); state.risks.clear(); state.reasons.clear();

    $('filter-date-field').value = 'orderDate';
    $('filter-start-date').value = '';
    $('filter-end-date').value = '';
    $('filter-keyword').value = '';
    numBindings.forEach(([id]) => { $(id).value = ''; });
    document.querySelectorAll('.seg__btn').forEach(b => {
      b.setAttribute('aria-pressed', String(b.dataset.range === 'all'));
    });
    syncMultiselectLabels();
    closeAllDropdowns();
    renderAll();
  });

  // 图 ⇄ 表视图切换（状态在筛选刷新后保留）
  document.querySelectorAll('.view-toggle').forEach(btn => {
    btn.addEventListener('click', () => {
      const key = btn.dataset.viewToggle;
      state.viewTable[key] = !state.viewTable[key];
      btn.setAttribute('aria-pressed', String(state.viewTable[key]));
      btn.querySelector('.view-toggle__text').textContent = state.viewTable[key] ? '切换图表' : '切换表格';
      renderAll();
    });
  });

  // 窗口尺寸变化后防抖重绘趋势图
  window.addEventListener('resize', debounce(() => {
    renderTrend(lastSlice.length ? lastSlice : getFilteredOrders());
  }, 150));

  /* ==================== 13. 初始化：先验证登录（服务端会话），再取数渲染 ====================
   * 安全模型：会话凭证是 httpOnly cookie，JS 无法读取也无法伪造；
   * 是否放行完全由 /api/auth/me 的校验结果决定。验证通过前页面只有遮罩，
   * 不渲染任何业务数据（file:// 直开、后端不在线等场景一律不放行）。
   */

  async function bootstrap() {
    if (!/^https?:$/.test(location.protocol)) {
      showGateError('看板需登录后使用：请启动后端服务（005后端工程师 · npm start），然后访问 http://localhost:3000/');
      return;
    }

    // 1) 验证登录
    let me;
    try {
      const res = await fetch('/api/auth/me', { credentials: 'same-origin' });
      if (res.status === 401) { goLogin(); return; }
      if (!res.ok) throw new Error('HTTP ' + res.status);
      me = (await res.json()).user;
    } catch (e) {
      showGateError('无法连接后端服务，登录状态无法验证。请确认服务已启动（005后端工程师 · npm start）后刷新页面。');
      return;
    }

    // 2) 页头用户信息与退出
    $('user-name').textContent = me.displayName || me.username;
    $('user-chip').hidden = false;
    const logoutBtn = $('logout-btn');
    logoutBtn.hidden = false;
    logoutBtn.addEventListener('click', async () => {
      try { await fetch('/api/auth/logout', { method: 'POST', credentials: 'same-origin' }); } catch (e) { /* 忽略 */ }
      goLogin();
    });

    // 3) 取数（失败回退内置模拟数据；401 说明会话刚过期，回登录页）
    try {
      const meta = await loadOrdersFromApi();
      dataSourceLabel = `MySQL 数据库（API 实时读取 ${meta.count} 单）`;
    } catch (e) {
      if (e.status === 401) { goLogin(); return; }
      console.warn('[数据源] API 取数失败，已回退内置模拟数据：', e.message || e);
      dataSourceLabel = `内置模拟数据 ${ORDERS.length} 单（API 不可用已回退）`;
    }

    applyTheme();
    renderAll();
    hideGate();
  }

  bootstrap();
})();
