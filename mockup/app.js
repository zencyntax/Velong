const STAGES = [
  { min: 0, code: 'egg', label: 'Telur' },
  { min: 1, code: 'baby', label: 'Bayi' },
  { min: 7, code: 'junior', label: 'Remaja' },
  { min: 30, code: 'adult', label: 'Dewasa' },
  { min: 50, code: 'elite', label: 'Elit' },
  { min: 100, code: 'legend', label: 'Legenda' },
  { min: 300, code: 'mythic', label: 'Abadi' },
];

function stageForStreak(days) {
  let current = STAGES[0];
  for (const s of STAGES) {
    if (days >= s.min) current = s;
  }
  const idx = STAGES.indexOf(current);
  return { ...current, next: idx + 1 < STAGES.length ? STAGES[idx + 1] : null };
}

const SPECIES_INFO = {
  tirta: { name: 'Tirta', blurb: 'Tetes air yang suka berlari' },
  lumo: { name: 'Lumo', blurb: 'Tunas daun yang tumbuh saat kamu bergerak' },
  koral: { name: 'Koral', blurb: 'Si ramping yang betah bersepeda' },
};

function createInitialState() {
  return {
    viewMode: 'phone', // 'phone' | 'overview'
    screen: 'home', // 'auth' | 'onboarding' | 'home' | 'feed' | 'track' | 'missions' | 'rank' | 'profile'
    authRegister: false,
    species: 'tirta',
    petName: 'Tirta',
    displayName: 'Raka Pratama',
    username: 'raka_run',
    weightKg: 66,
    baseWaterMl: 2000,
    sweatDebtMl: 450,
    consumedWaterMl: 1750,
    streakDays: 9,
    longestStreak: 9,
    shields: 2,
    xp: 480,
    coins: 190,
    readinessScore: 84,
    workoutDoneToday: true,
    feedScope: 'public',
    rankPeriod: 'weekly',
    rankMetric: 'consistency',
    statsPeriod: 'weekly',
    trackSport: 'run',
    trackRecording: false,
    trackPaused: false,
    trackSec: 1520,
    trackDistanceM: 4280,
    mysteryRouteActive: true,
    mysteryDistanceKm: 3,
    mysteryCheckpointsClaimed: 2,
    fogOpenPct: 14.2,
    storyAccent: '#ff5406',
    activeSheet: null, // null | { type: 'post', id } | { type: 'publish' } | { type: 'story' } | { type: 'addFriend' } | { type: 'inviteDuo' }
    toast: null,
    duoPartner: {
      name: 'Nadia Putri',
      username: 'nadia_gowes',
      streak: 6,
      partnerDoneToday: true,
    },
    posts: [
      {
        id: 'p1',
        displayName: 'Nadia Putri',
        username: 'nadia_gowes',
        streak: 12,
        sport: 'RIDE',
        distanceM: 18400,
        durationSec: 2740,
        paceSecKm: 149,
        sweatMl: 620,
        visibility: 'public',
        timeAgo: '24 menit lalu',
        caption: 'Gowes pagi keliling kota, sempat mampir 2 Mystery Checkpoint!',
        kudos: 14,
        liked: false,
        comments: [
          { name: 'Raka Pratama', time: '10 menit lalu', body: 'Kenceng banget pagi ini, jangan lupa elektrolit!' },
        ],
      },
      {
        id: 'p2',
        displayName: 'Dimas Arya',
        username: 'dimas_trail',
        streak: 5,
        sport: 'RUN',
        distanceM: 5300,
        durationSec: 1790,
        paceSecKm: 338,
        sweatMl: 480,
        visibility: 'friends',
        timeAgo: '2 jam lalu',
        caption: 'Lari santai buka Fog of War area taman kota.',
        kudos: 8,
        liked: true,
        comments: [],
      },
    ],
    missions: [
      {
        id: 'm1',
        cadence: 'Harian',
        title: 'Target Minum Harian',
        desc: 'Catat minimal 2.000 ml cairan hari ini.',
        progress: 1750,
        target: 2000,
        xp: 30,
        coins: 15,
        claimed: false,
      },
      {
        id: 'm2',
        cadence: 'Harian',
        title: 'Bergerak 3 km',
        desc: 'Selesaikan lari, sepeda, atau jalan sejauh 3 km.',
        progress: 3000,
        target: 3000,
        xp: 50,
        coins: 25,
        claimed: false,
      },
      {
        id: 'm3',
        cadence: 'Mingguan',
        title: 'Pemburu Checkpoint',
        desc: 'Klaim 3 Mystery Checkpoint dari Mystery Route.',
        progress: 2,
        target: 3,
        xp: 120,
        coins: 60,
        claimed: false,
      },
    ],
    shop: [
      { id: 's1', name: 'Streak Shield', desc: 'Lindungi streak otomatis saat absen 1 hari.', price: 60, owned: 2 },
      { id: 's2', name: 'Sepatu Ember', desc: 'Sepatu lari oranye untuk HydraPet.', price: 80, owned: 1, equipped: true },
      { id: 's3', name: 'Helm Aero Sky', desc: 'Helm sepeda biru untuk menemani gowes.', price: 90, owned: 0, equipped: false },
    ],
    friendsRanking: [
      { name: 'Nadia Putri', username: 'nadia_gowes', consistency: 465, distanceM: 38200, streak: 12, isMe: false },
      { name: 'Raka Pratama', username: 'raka_run', consistency: 420, distanceM: 24500, streak: 9, isMe: true },
      { name: 'Dimas Arya', username: 'dimas_trail', consistency: 310, distanceM: 16400, streak: 5, isMe: false },
    ],
    statsByPeriod: {
      weekly: { sessions: 4, distanceM: 24500, durationSec: 8640, calories: 1420, sweatMl: 1850 },
      monthly: { sessions: 15, distanceM: 92400, durationSec: 32100, calories: 5410, sweatMl: 6900 },
      yearly: { sessions: 128, distanceM: 764200, durationSec: 268400, calories: 44800, sweatMl: 54200 },
      allTime: { sessions: 186, distanceM: 1120500, durationSec: 394200, calories: 65300, sweatMl: 78900 },
    },
    history: [
      { id: 'w1', sport: 'Lari', timeAgo: 'Hari ini', distanceM: 5230, durationSec: 1790, pace: '5:42', mystery: true },
      { id: 'w2', sport: 'Sepeda', timeAgo: '2 hari lalu', distanceM: 14200, durationSec: 2460, pace: '2:53', mystery: false },
    ],
  };
}

let state = createInitialState();
let trackTimer = null;

function petImg(species = state.species, stage = stageForStreak(Math.max(state.streakDays, state.longestStreak)).code) {
  return `../assets/images/pets/${species}_${stage}.png`;
}

function petImgFallback(species = state.species, stage = stageForStreak(Math.max(state.streakDays, state.longestStreak)).code) {
  return `../assets/images/pets/${species}_${stage}.jpeg`;
}

function petImgTag(species, stage, alt) {
  return `<img src="${petImg(species, stage)}" data-fallback="${petImgFallback(species, stage)}" onerror="if(this.dataset.fallback){this.src=this.dataset.fallback;this.removeAttribute('data-fallback');}" alt="${alt}" />`;
}

function fmtKm(meters) {
  return (meters / 1000).toFixed(2).replace('.', ',');
}

function fmtDur(sec) {
  const h = Math.floor(sec / 3600);
  const m = Math.floor((sec % 3600) / 60);
  const s = sec % 60;
  const mm = String(m).padStart(2, '0');
  const ss = String(s).padStart(2, '0');
  return h > 0 ? `${h}:${mm}:${ss}` : `${m}:${ss}`;
}

function fmtPace(secKm) {
  if (!secKm) return '-:--';
  return `${Math.floor(secKm / 60)}:${String(Math.round(secKm % 60)).padStart(2, '0')}`;
}

function computeHydrationStatus() {
  const target = state.baseWaterMl + state.sweatDebtMl;
  const ratio = state.consumedWaterMl / target;
  if (ratio >= 0.85) return { label: 'Terhidrasi baik', color: 'var(--color-verdant-green)', cls: 'green-text', mood: 'Bersemangat', moodColor: '#00b33f', line: 'Air cukup, badan gerak. Aku lagi senang-senangnya.' };
  if (ratio >= 0.55) return { label: 'Mulai haus', color: 'var(--color-ember-orange)', cls: '', mood: 'Habis olahraga', moodColor: '#ff5406', line: `Keringatmu tadi banyak. Masih kurang ${target - state.consumedWaterMl} ml buat pulih.` };
  return { label: 'Butuh cairan', color: 'var(--color-signal-red-orange)', cls: 'warn-text', mood: 'Haus', moodColor: '#00a9dd', line: 'Aku mulai layu. Segelas air dulu, ya?' };
}

function showToast(msg) {
  state.toast = msg;
  render();
  setTimeout(() => {
    if (state.toast === msg) {
      state.toast = null;
      render();
    }
  }, 2400);
}

function navSvg(tab) {
  const icons = {
    home: '<path d="M3 10.5 12 3l9 7.5V20a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1z"/>',
    feed: '<path d="M4 6h16M4 12h16M4 18h10"/>',
    track: '<circle cx="12" cy="12" r="9"/><polygon points="10,8 16,12 10,16" fill="currentColor" stroke="none"/>',
    missions: '<path d="M5 21V4m0 0h11l-2 4 2 4H5"/>',
    rank: '<path d="M4 20V10h4v10M10 20V4h4v16M16 20v-7h4v7"/>',
  };
  return `<svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round">${icons[tab]}</svg>`;
}

function renderScreenBody(screenName) {
  const targetMl = state.baseWaterMl + state.sweatDebtMl;
  const hyd = computeHydrationStatus();
  const ratio = Math.min(1, state.consumedWaterMl / targetMl);

  if (screenName === 'auth') {
    return `
      <div class="phone-body">
        <div style="margin-top:14px">
          <h1 class="two-tone"><span class="accent-ember">${state.authRegister ? 'Mulai' : 'Lanjutkan'}</span> perjalanan sehatmu di Velo</h1>
          <p class="muted" style="margin-top:8px">Olahraga terukur, hidrasi terjaga, dan HydraPet yang tumbuh bersama konsistensimu.</p>
        </div>
        ${state.authRegister ? `
          <input class="velo-input" value="${state.username}" placeholder="Username" />
          <input class="velo-input" value="${state.displayName}" placeholder="Nama Tampilan" />
        ` : ''}
        <input class="velo-input" value="raka@velo.app" placeholder="Email" />
        <input class="velo-input" type="password" value="••••••" placeholder="Kata Sandi" />
        <button class="btn-primary" data-action="login">${state.authRegister ? 'Buat Akun' : 'Masuk'}</button>
        <button class="btn-text" data-action="toggle-auth">${state.authRegister ? 'Sudah punya akun? Masuk' : 'Belum punya akun? Daftar gratis'}</button>
      </div>
    `;
  }

  if (screenName === 'onboarding') {
    return `
      <div class="phone-body">
        <h1 class="two-tone"><span class="accent-sky">Kenali</span> tubuh &amp; HydraPet kamu</h1>
        <p class="muted">Berat badan dipakai untuk menghitung keringat yang hilang setelah olahraga.</p>
        <input class="velo-input" value="${state.weightKg} kg" aria-label="Berat Badan" />
        <input class="velo-input" value="${state.baseWaterMl} ml / hari" aria-label="Target Minum" />
        <div class="section-title">Pilih HydraPet Awal</div>
        ${Object.entries(SPECIES_INFO).map(([code, info]) => `
          <div class="velo-card ${state.species === code ? 'dark' : ''}" style="cursor:pointer;padding:14px" data-action="pick-species" data-species="${code}">
            <div class="pet-row">
              <div class="pet-avatar" style="width:52px;height:52px;border-width:2px">
                ${petImgTag(code, 'baby', info.name)}
              </div>
              <div>
                <div style="font-weight:800;font-size:15px">${info.name}</div>
                <div style="font-size:12px;opacity:0.8">${info.blurb}</div>
              </div>
            </div>
          </div>
        `).join('')}
        <button class="btn-primary" data-action="go-screen" data-screen="home">Mulai Pakai Velo</button>
      </div>
    `;
  }

  if (screenName === 'home') {
    const bestStreak = Math.max(state.streakDays, state.longestStreak);
    const stage = stageForStreak(bestStreak);
    return `
      <div class="phone-body">
        <div class="top-row">
          <h1 class="two-tone"><span class="accent-ember">Velo</span> ${state.displayName.split(' ')[0]}</h1>
          <button class="icon-btn" title="Profil" data-action="go-screen" data-screen="profile">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><circle cx="12" cy="8" r="4"/><path d="M4 20c1.5-4 14.5-4 16 0"/></svg>
          </button>
        </div>

        <div class="pet-hero-card ${state.species}">
          <div class="pet-hero-art">
            ${petImgTag(state.species, stage.code, state.petName)}
          </div>
          <div class="pet-hero-info">
            <div style="display:flex;align-items:center;gap:6px;flex-wrap:wrap">
              <strong style="font-size:20px;line-height:1.15">${state.petName}</strong>
              <span class="velo-tag" style="padding:4px 10px;font-size:11px">${stage.label}</span>
            </div>
            <div class="pet-streak-line">
              <svg width="15" height="15" viewBox="0 0 24 24" fill="var(--color-ember-orange)" style="flex-shrink:0"><path d="M12 2c1 4-2 6-2 9a3 3 0 0 0 6 0c0-2-1-4-1-4s4 3 4 8a7 7 0 1 1-14 0c0-5 4-9 7-13z"/></svg>
              <span>${state.streakDays} Hari Streak</span>
            </div>
            <div>
              <span class="velo-tag" style="padding:4px 10px;font-size:11px">${state.shields} Shield</span>
            </div>
            <div class="muted" style="font-size:11.5px;line-height:1.35">
              ${stage.next ? `Menuju ${stage.next.label} (${bestStreak}/${stage.next.min} hari)` : 'Evolusi maksimal tercapai'}
            </div>
          </div>
        </div>

        <div class="velo-card">
          <div class="top-row" style="margin-bottom:12px">
            <h2 class="card-title">Hidrasi &amp; Sweat Debt</h2>
            <span class="velo-tag ${hyd.cls}">${hyd.label}</span>
          </div>
          <div class="metric-row" style="margin-bottom:12px">
            <div>
              <div class="metric-val">${state.consumedWaterMl.toLocaleString('id-ID')} <span class="metric-unit">ml</span></div>
              <div class="metric-lbl">Tercatat</div>
            </div>
            <div>
              <div class="metric-val">${targetMl.toLocaleString('id-ID')} <span class="metric-unit">ml</span></div>
              <div class="metric-lbl">Target (+${state.sweatDebtMl} keringat)</div>
            </div>
          </div>
          <div class="progress-track" style="margin-bottom:14px">
            <div class="progress-fill" style="width:${Math.round(ratio * 100)}%;background:var(--color-sky-blue)"></div>
          </div>
          <div class="chip-row">
            <button class="btn-outline sm" data-action="drink" data-ml="250">+250 ml</button>
            <button class="btn-outline sm" data-action="drink" data-ml="500">+500 ml</button>
            <button class="btn-outline sm" data-action="drink" data-ml="690">+600 ml Elektrolit</button>
          </div>
        </div>

        <div class="velo-card">
          <div class="top-row" style="margin-bottom:6px">
            <h2 class="card-title">Kesiapan Tubuh</h2>
            <strong style="font-size:20px;color:var(--color-verdant-green)">${state.readinessScore}/100</strong>
          </div>
          <div style="font-weight:700;font-size:14px;margin-bottom:4px">Siap gas</div>
          <p class="muted" style="font-size:13px">Beban dan cairan seimbang. Hari yang baik untuk sesi utama.</p>
        </div>

        <button class="btn-primary" data-action="go-screen" data-screen="track">Mulai Tracking Olahraga</button>
      </div>
    `;
  }

  if (screenName === 'feed') {
    const visible = state.posts.filter((p) => state.feedScope === 'public' ? p.visibility === 'public' : true);
    return `
      <div class="phone-body">
        <h1 class="two-tone"><span class="accent-ember">Aktivitas</span> komunitas Velo</h1>
        <div class="segmented" style="width:100%">
          <button class="seg-btn ${state.feedScope === 'public' ? 'active' : ''}" style="flex:1" data-action="feed-scope" data-scope="public">Publik</button>
          <button class="seg-btn ${state.feedScope === 'friends' ? 'active' : ''}" style="flex:1" data-action="feed-scope" data-scope="friends">Teman</button>
        </div>
        ${visible.map((p) => `
          <div class="velo-card" style="cursor:pointer" data-action="open-post" data-id="${p.id}">
            <div class="top-row" style="margin-bottom:10px">
              <div style="display:flex;align-items:center;gap:10px">
                <div class="avatar-circle">${p.displayName[0]}</div>
                <div>
                  <div style="font-weight:800;font-size:14px">${p.displayName}</div>
                  <div class="muted" style="font-size:12px">@${p.username} • ${p.timeAgo}</div>
                </div>
              </div>
              <span class="velo-tag" style="color:var(--color-ember-orange)">${p.streak}d</span>
            </div>
            <p style="margin:0 0 12px;font-size:14px;line-height:1.45">${p.caption}</p>
            <div class="velo-card white" style="padding:14px;margin-bottom:10px">
              <div class="metric-row">
                <div><div class="metric-val" style="font-size:20px">${fmtKm(p.distanceM)} <span class="metric-unit">km</span></div><div class="metric-lbl">${p.sport}</div></div>
                <div><div class="metric-val" style="font-size:20px">${fmtDur(p.durationSec)}</div><div class="metric-lbl">Durasi</div></div>
                <div><div class="metric-val" style="font-size:20px">${fmtPace(p.paceSecKm)} <span class="metric-unit">/km</span></div><div class="metric-lbl">Pace</div></div>
              </div>
            </div>
            <div style="display:flex;gap:16px">
              <button class="btn-text" style="text-decoration:none;color:${p.liked ? 'var(--color-ember-orange)' : 'var(--color-graphite)'}" data-action="toggle-kudos" data-id="${p.id}">♥ ${p.kudos} Kudos</button>
              <button class="btn-text" style="text-decoration:none" data-action="open-post" data-id="${p.id}">💬 ${p.comments.length} Komentar</button>
            </div>
          </div>
        `).join('')}
      </div>
    `;
  }

  if (screenName === 'track') {
    return `
      <div class="phone-body no-pad">
        <div class="map-canvas">
          <div class="map-overlay-tags">
            <span class="velo-tag">Area Terbuka ${state.fogOpenPct.toFixed(1)}%</span>
            ${state.mysteryRouteActive ? `<span class="velo-tag iris">Mystery ${state.mysteryCheckpointsClaimed}/3</span>` : ''}
          </div>
          <svg viewBox="0 0 390 420" width="100%" height="100%" preserveAspectRatio="xMidYMid slice">
            <rect width="390" height="420" fill="#e9efec"/>
            <path d="M0 90 H390 M0 200 H390 M0 320 H390 M90 0 V420 M220 0 V420 M330 0 V420" stroke="#ffffff" stroke-width="10"/>
            <path d="M35 360 L150 260 L260 280 L345 140" stroke="#cfd8d3" stroke-width="6" fill="none"/>
            <rect x="90" y="90" width="60" height="60" fill="rgba(0,179,63,0.18)" stroke="rgba(0,179,63,0.4)"/>
            <rect x="150" y="90" width="60" height="60" fill="rgba(0,179,63,0.18)" stroke="rgba(0,179,63,0.4)"/>
            <rect x="150" y="150" width="60" height="60" fill="rgba(0,179,63,0.18)" stroke="rgba(0,179,63,0.4)"/>
            ${state.mysteryRouteActive ? `
              <path d="M180 230 C130 140, 220 75, 295 145 C325 190, 240 255, 180 230" fill="none" stroke="#5856de" stroke-width="5" stroke-dasharray="8 6"/>
              <circle cx="155" cy="125" r="10" fill="${state.mysteryCheckpointsClaimed >= 1 ? '#00b33f' : '#5856de'}"/>
              <circle cx="265" cy="108" r="10" fill="${state.mysteryCheckpointsClaimed >= 2 ? '#00b33f' : '#5856de'}"/>
              <circle cx="285" cy="200" r="10" fill="${state.mysteryCheckpointsClaimed >= 3 ? '#00b33f' : '#5856de'}"/>
            ` : ''}
            <path d="M180 230 L165 180 L155 125 L210 105" fill="none" stroke="#ff5406" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/>
            <circle cx="210" cy="105" r="9" fill="#ff5406" stroke="#ffffff" stroke-width="3"/>
          </svg>
        </div>

        <div class="tracker-panel">
          ${state.mysteryRouteActive ? `<div style="font-size:12px;font-weight:700;color:var(--color-iris)">Rute Misteri siap! Ikuti pin untuk klaim Mystery Chest.</div>` : ''}
          ${!state.trackRecording ? `
            <div class="chip-row">
              ${[['run', 'Lari'], ['ride', 'Sepeda'], ['walk', 'Jalan']].map(([code, lbl]) => `
                <button class="chip ${state.trackSport === code ? 'selected' : ''}" data-action="set-sport" data-sport="${code}">${lbl}</button>
              `).join('')}
            </div>
            <div style="display:flex;gap:8px;align-items:center">
              <button class="btn-outline" style="flex:1" data-action="spin-mystery">Spin Mystery (${state.mysteryDistanceKm} km)</button>
              <button class="chip" data-action="cycle-mystery-km">${state.mysteryDistanceKm} km</button>
            </div>
            <button class="btn-primary" data-action="start-track">Mulai ${state.trackSport === 'run' ? 'Lari' : state.trackSport === 'ride' ? 'Sepeda' : 'Jalan'}</button>
          ` : `
            <div class="metric-row">
              <div><div class="metric-val">${fmtKm(state.trackDistanceM)} <span class="metric-unit">km</span></div><div class="metric-lbl">Jarak</div></div>
              <div><div class="metric-val">${fmtDur(state.trackSec)}</div><div class="metric-lbl">Waktu</div></div>
              <div><div class="metric-val">${fmtPace(state.trackSec / (state.trackDistanceM / 1000))} <span class="metric-unit">/km</span></div><div class="metric-lbl">Pace</div></div>
            </div>
            <div style="display:flex;gap:10px">
              <button class="btn-outline" style="flex:1" data-action="pause-track">${state.trackPaused ? 'Lanjut' : 'Jeda'}</button>
              <button class="btn-primary danger" style="flex:1" data-action="finish-track">Selesai</button>
            </div>
          `}
        </div>
      </div>
    `;
  }

  if (screenName === 'missions') {
    const level = Math.floor(Math.sqrt(state.xp / 40)) + 1;
    return `
      <div class="phone-body">
        <h1 class="two-tone"><span class="accent-plum">Misi</span> &amp; XP Shop</h1>
        <div class="tag-row">
          <span class="velo-tag">Level ${level} (${state.xp} XP)</span>
          <span class="velo-tag">${state.coins} Koin</span>
          <span class="velo-tag">${state.shields} Shield</span>
        </div>

        <div class="section-title">
          <span>Duo Streak</span>
          <button class="btn-text" data-action="open-invite-duo">Ajak Teman</button>
        </div>
        <div class="velo-card" style="display:flex;align-items:center;gap:12px">
          <div style="color:var(--color-ember-orange)">
            <svg width="28" height="28" viewBox="0 0 24 24" fill="currentColor"><path d="M12 2c1 4-2 6-2 9a3 3 0 0 0 6 0c0-2-1-4-1-4s4 3 4 8a7 7 0 1 1-14 0c0-5 4-9 7-13z"/></svg>
          </div>
          <div style="flex:1">
            <div style="font-weight:800;font-size:14px">${state.duoPartner.name} (@${state.duoPartner.username})</div>
            <div class="muted" style="font-size:12px">Partner sudah aman hari ini</div>
          </div>
          <strong style="font-size:18px">${state.duoPartner.streak} hari</strong>
        </div>

        <div class="section-title">Misi Harian &amp; Mingguan</div>
        ${state.missions.map((m) => {
          const done = m.progress >= m.target;
          const pct = Math.min(100, Math.round((m.progress / m.target) * 100));
          return `
            <div class="velo-card">
              <div class="top-row" style="margin-bottom:8px">
                <span class="velo-tag">${m.cadence}</span>
                <span style="font-size:12px;font-weight:700;color:var(--color-iris)">+${m.xp} XP • ${m.coins} Koin</span>
              </div>
              <div style="font-weight:800;font-size:16px">${m.title}</div>
              <p class="muted" style="font-size:13px;margin:4px 0 12px">${m.desc}</p>
              <div class="progress-track" style="margin-bottom:10px">
                <div class="progress-fill" style="width:${pct}%;background:${done ? 'var(--color-verdant-green)' : 'var(--color-ember-orange)'}"></div>
              </div>
              <div class="top-row">
                <span class="muted" style="font-size:12px">${m.progress.toLocaleString('id-ID')} / ${m.target.toLocaleString('id-ID')}</span>
                ${m.claimed ? `<span class="velo-tag green-text">Diklaim</span>` : done ? `<button class="btn-primary" style="width:auto;padding:8px 16px;font-size:13px" data-action="claim-mission" data-id="${m.id}">Klaim</button>` : ''}
              </div>
            </div>
          `;
        }).join('')}

        <div class="section-title">XP Shop</div>
        ${state.shop.map((item) => `
          <div class="velo-card" style="display:flex;align-items:center;gap:12px">
            <div style="flex:1">
              <div style="font-weight:800;font-size:14px">${item.name}</div>
              <div class="muted" style="font-size:12px">${item.desc}</div>
              ${item.owned > 0 ? `<div style="font-size:11px;font-weight:700;color:var(--color-verdant-green);margin-top:3px">Dimiliki: ${item.owned}</div>` : ''}
            </div>
            <button class="btn-outline sm" data-action="buy-item" data-id="${item.id}">${item.price} Koin</button>
          </div>
        `).join('')}
      </div>
    `;
  }

  if (screenName === 'rank') {
    const sorted = [...state.friendsRanking].sort((a, b) => {
      if (state.rankMetric === 'distance') return b.distanceM - a.distanceM;
      if (state.rankMetric === 'streak') return b.streak - a.streak;
      return b.consistency - a.consistency;
    });
    return `
      <div class="phone-body">
        <div class="top-row">
          <h1 class="two-tone"><span class="accent-iris">Ranking</span> Teman &amp; Liga</h1>
          <button class="btn-outline sm" data-action="open-add-friend">+ Tambah</button>
        </div>

        <div class="section-title">Friends Ranking</div>
        <div class="segmented" style="width:100%">
          <button class="seg-btn ${state.rankPeriod === 'weekly' ? 'active' : ''}" style="flex:1" data-action="rank-period" data-period="weekly">Mingguan</button>
          <button class="seg-btn ${state.rankPeriod === 'monthly' ? 'active' : ''}" style="flex:1" data-action="rank-period" data-period="monthly">Bulanan</button>
        </div>

        <div class="chip-row">
          ${[['consistency', 'Konsistensi'], ['distance', 'Jarak'], ['streak', 'Streak']].map(([code, lbl]) => `
            <button class="chip ${state.rankMetric === code ? 'selected' : ''}" data-action="rank-metric" data-metric="${code}">${lbl}</button>
          `).join('')}
        </div>

        ${sorted.map((r, i) => {
          const factor = state.rankPeriod === 'monthly' ? 3 : 1;
          const val = state.rankMetric === 'distance'
            ? `${fmtKm(r.distanceM * factor)} km`
            : state.rankMetric === 'streak'
              ? `${r.streak} hari`
              : `${r.consistency * factor} pts`;
          return `
            <div class="velo-card ${r.isMe ? 'dark' : ''}" style="display:flex;align-items:center;gap:14px">
              <strong style="font-size:20px;color:${r.isMe ? 'var(--color-ember-orange)' : 'var(--color-graphite)'}">#${i + 1}</strong>
              <div style="flex:1">
                <div style="font-weight:800;font-size:14px">${r.isMe ? `${r.name} (Kamu)` : r.name}</div>
                <div style="font-size:12px;opacity:0.75">@${r.username}</div>
              </div>
              <strong style="font-size:16px">${val}</strong>
            </div>
          `;
        }).join('')}

        <div class="section-title">Liga Mingguan (SILVER)</div>
        <div class="velo-card white" style="display:flex;align-items:center;gap:12px">
          <strong>#1</strong>
          <div style="flex:1;font-weight:700;font-size:14px">${state.displayName} (@${state.username})</div>
          <strong>420 pts</strong>
        </div>
      </div>
    `;
  }

  // 'profile'
  const ps = state.statsByPeriod[state.statsPeriod];
  const level = Math.floor(Math.sqrt(state.xp / 40)) + 1;
  return `
    <div class="phone-body">
      <div class="top-row">
        <button class="icon-btn" title="Kembali" data-action="go-screen" data-screen="home">←</button>
        <strong style="font-size:18px">Profil Saya</strong>
        <button class="icon-btn" title="Edit" data-action="toast" data-msg="Edit profil tersimpan">✎</button>
      </div>

      <div class="velo-card">
        <div class="pet-row" style="margin-bottom:14px">
          <div class="avatar-circle" style="width:54px;height:54px;background:var(--color-ember-orange);color:var(--color-paper-white);font-size:22px">${state.displayName[0]}</div>
          <div style="flex:1">
            <div style="font-weight:800;font-size:17px">${state.displayName}</div>
            <div class="muted" style="font-size:13px">@${state.username}</div>
          </div>
          <span class="velo-tag">SILVER</span>
        </div>
        <div class="top-row" style="margin-bottom:6px">
          <strong style="font-size:14px">Level ${level}</strong>
          <span class="muted" style="font-size:12px">${state.xp} XP</span>
        </div>
        <div class="progress-track" style="margin-bottom:12px">
          <div class="progress-fill" style="width:68%;background:var(--color-plum)"></div>
        </div>
        <div class="tag-row">
          <span class="velo-tag">${state.weightKg} kg</span>
          <span class="velo-tag">Target ${state.baseWaterMl.toLocaleString('id-ID')} ml</span>
          <span class="velo-tag">${state.coins} Koin</span>
        </div>
      </div>

      <h2 class="two-tone two-tone-sm"><span class="accent-ember">Statistik</span> Aktivitas Kamu</h2>
      <div class="chip-row">
        ${[['weekly', 'Mingguan'], ['monthly', 'Bulanan'], ['yearly', 'Tahunan'], ['allTime', 'Semua']].map(([k, lbl]) => `
          <button class="chip ${state.statsPeriod === k ? 'selected' : ''}" data-action="stats-period" data-period="${k}">${lbl}</button>
        `).join('')}
      </div>

      <div class="velo-card">
        <div class="metric-row" style="margin-bottom:14px">
          <div><div class="metric-val">${fmtKm(ps.distanceM)} <span class="metric-unit">km</span></div><div class="metric-lbl">Total Jarak</div></div>
          <div><div class="metric-val">${ps.sessions}</div><div class="metric-lbl">Sesi</div></div>
        </div>
        <div style="height:1px;background:var(--color-hairline);margin-bottom:14px"></div>
        <div class="metric-row">
          <div><div class="metric-val" style="font-size:20px">${fmtDur(ps.durationSec)}</div><div class="metric-lbl">Durasi</div></div>
          <div><div class="metric-val" style="font-size:20px">${ps.calories.toLocaleString('id-ID')} <span class="metric-unit">kcal</span></div><div class="metric-lbl">Kalori</div></div>
          <div><div class="metric-val" style="font-size:20px">${ps.sweatMl.toLocaleString('id-ID')} <span class="metric-unit">ml</span></div><div class="metric-lbl">Keringat</div></div>
        </div>
      </div>

      <div class="section-title">HydraPet &amp; Evolusi</div>
      <div class="velo-card">
        <div class="pet-row">
          <div class="pet-avatar" style="width:68px;height:68px">
            ${petImgTag(state.species, stageForStreak(Math.max(state.streakDays, state.longestStreak)).code, state.petName)}
          </div>
          <div>
            <div style="font-weight:800;font-size:15px">${state.petName} • ${stageForStreak(Math.max(state.streakDays, state.longestStreak)).label}</div>
            <div class="muted" style="font-size:12px">Rekor terbaik: ${state.longestStreak} hari streak</div>
          </div>
        </div>
      </div>

      <div class="section-title">Riwayat Olahraga</div>
      ${state.history.map((w) => `
        <div class="velo-card">
          <div class="top-row" style="margin-bottom:10px">
            <div class="tag-row">
              <span class="velo-tag">${w.sport}</span>
              ${w.mystery ? `<span class="velo-tag" style="color:var(--color-iris)">Mystery</span>` : ''}
            </div>
            <span class="muted" style="font-size:12px">${w.timeAgo}</span>
          </div>
          <div class="metric-row" style="margin-bottom:12px">
            <div><div class="metric-val" style="font-size:20px">${fmtKm(w.distanceM)} <span class="metric-unit">km</span></div><div class="metric-lbl">Jarak</div></div>
            <div><div class="metric-val" style="font-size:20px">${fmtDur(w.durationSec)}</div><div class="metric-lbl">Durasi</div></div>
            <div><div class="metric-val" style="font-size:20px">${w.pace} <span class="metric-unit">/km</span></div><div class="metric-lbl">Pace</div></div>
          </div>
          <div class="chip-row">
            <button class="btn-outline sm" data-action="open-publish">Posting</button>
            <button class="btn-outline sm" data-action="open-story">Story Card</button>
          </div>
        </div>
      `).join('')}

      <button class="btn-outline" style="color:var(--color-signal-deep);border-color:var(--color-signal-deep)" data-action="go-screen" data-screen="auth">Keluar dari Akun</button>
    </div>
  `;
}

function renderSheet() {
  if (!state.activeSheet) return '';
  const sh = state.activeSheet;

  if (sh.type === 'post') {
    const p = state.posts.find((x) => x.id === sh.id);
    if (!p) return '';
    return `
      <div class="sheet-backdrop" data-action="close-sheet">
        <div class="sheet-panel" onclick="event.stopPropagation()">
          <div class="sheet-handle"></div>
          <div class="top-row">
            <strong style="font-size:17px">${p.displayName}</strong>
            <button class="btn-text" data-action="close-sheet">Tutup</button>
          </div>
          <p style="margin:0;font-size:14px">${p.caption}</p>
          <div class="section-title">Komentar (${p.comments.length})</div>
          ${p.comments.length === 0 ? `<p class="muted">Belum ada komentar. Beri semangat pertama!</p>` : p.comments.map((c) => `
            <div class="velo-card" style="padding:12px">
              <div style="font-weight:800;font-size:13px">${c.name} <span class="muted" style="font-weight:600;font-size:11px">• ${c.time}</span></div>
              <div style="font-size:13px;margin-top:4px">${c.body}</div>
            </div>
          `).join('')}
          <div style="display:flex;gap:8px">
            <input id="comment-input" class="velo-input" placeholder="Tulis komentar semangat..." />
            <button class="btn-primary" style="width:auto;padding:0 18px" data-action="send-comment" data-id="${p.id}">Kirim</button>
          </div>
        </div>
      </div>
    `;
  }

  if (sh.type === 'publish') {
    return `
      <div class="sheet-backdrop" data-action="close-sheet">
        <div class="sheet-panel" onclick="event.stopPropagation()">
          <div class="sheet-handle"></div>
          <h2 class="two-tone two-tone-sm"><span class="accent-ember">Bagikan</span> hasil latihanmu</h2>
          <input id="publish-caption" class="velo-input" value="Lari sore sambil buka Fog of War!" />
          <div class="chip-row">
            <span class="chip selected">Publik</span>
            <span class="chip">Teman Saja</span>
            <span class="chip">Privat</span>
          </div>
          <button class="btn-primary" data-action="submit-publish">Posting Aktivitas</button>
          <button class="btn-outline" data-action="open-story">Lihat Story Card 9:16</button>
        </div>
      </div>
    `;
  }

  if (sh.type === 'story') {
    return `
      <div class="sheet-backdrop" data-action="close-sheet">
        <div class="sheet-panel" onclick="event.stopPropagation()">
          <div class="sheet-handle"></div>
          <h2 class="two-tone two-tone-sm"><span class="accent-ember">Story Card</span> siap dibagikan</h2>
          <div class="chip-row">
            ${[['Ember', '#ff5406'], ['Sky', '#00a9dd'], ['Iris', '#5856de'], ['Verdant', '#00b33f']].map(([lbl, hex]) => `
              <button class="chip ${state.storyAccent === hex ? 'selected' : ''}" data-action="story-accent" data-hex="${hex}">${lbl}</button>
            `).join('')}
          </div>
          <div class="story-card-preview">
            <div class="top-row">
              <span class="velo-tag" style="background:${state.storyAccent};color:#ffffff">VELO • LARI</span>
              <span class="velo-tag">${state.streakDays}d Streak</span>
            </div>
            <div class="story-route-box">
              <svg viewBox="0 0 220 110" width="100%" height="100%">
                <path d="M24 88 C65 20, 125 95, 195 24" fill="none" stroke="${state.storyAccent}" stroke-width="6" stroke-linecap="round"/>
              </svg>
            </div>
            <div class="metric-row">
              <div><div class="metric-val" style="font-size:20px">${fmtKm(state.trackDistanceM)} <span class="metric-unit">km</span></div><div class="metric-lbl">Jarak</div></div>
              <div><div class="metric-val" style="font-size:20px">${fmtDur(state.trackSec)}</div><div class="metric-lbl">Durasi</div></div>
              <div><div class="metric-val" style="font-size:20px">+420 <span class="metric-unit">ml</span></div><div class="metric-lbl">Sweat Debt</div></div>
            </div>
            <div class="muted" style="font-size:12px">Didampingi ${state.petName} • Rehidrasi aktif</div>
          </div>
          <button class="btn-primary" data-action="toast" data-msg="Story Card PNG siap dibagikan ke IG/TikTok!">Bagikan Story Card</button>
        </div>
      </div>
    `;
  }

  return `
    <div class="sheet-backdrop" data-action="close-sheet">
      <div class="sheet-panel" onclick="event.stopPropagation()">
        <div class="sheet-handle"></div>
        <strong style="font-size:17px">${sh.type === 'addFriend' ? 'Tambah Teman' : 'Ajak Duo Streak'}</strong>
        <input class="velo-input" placeholder="Username teman (tanpa @)" />
        <button class="btn-primary" data-action="toast-close" data-msg="Undangan terkirim!">Kirim</button>
      </div>
    </div>
  `;
}

function renderPhoneFrame(screenName, { interactive = true } = {}) {
  const showNav = !['auth', 'onboarding', 'profile'].includes(screenName);
  return `
    <div class="phone-frame">
      <div class="status-bar">
        <span>09:41</span>
        <span>5G • 94%</span>
      </div>
      ${renderScreenBody(screenName)}
      ${showNav ? `
        <nav class="bottom-nav" aria-label="Navigasi Velo">
          ${[
            ['home', 'Home'],
            ['feed', 'Feed'],
            ['track', 'Track'],
            ['missions', 'Misi'],
            ['rank', 'Rank'],
          ].map(([tab, label]) => `
            <button type="button" class="nav-item ${screenName === tab ? 'active' : ''}" data-tab="${tab}" ${interactive ? `data-action="go-screen" data-screen="${tab}"` : ''}>
              ${navSvg(tab)}
              <span>${label}</span>
            </button>
          `).join('')}
        </nav>
      ` : ''}
      ${interactive ? renderSheet() : ''}
      ${interactive && state.toast ? `<div class="toast">${state.toast}</div>` : ''}
    </div>
  `;
}

function render() {
  const root = document.getElementById('studio-stage');
  if (state.viewMode === 'phone') {
    root.innerHTML = renderPhoneFrame(state.screen, { interactive: true });
  } else {
    const screens = [
      ['onboarding', '1. Onboarding & Pilih Pet'],
      ['home', '2. Home Dashboard & HydraPet'],
      ['feed', '3. Feed Publik & Komentar'],
      ['track', '4. Track & Mystery Route'],
      ['missions', '5. Misi, Duo Streak & XP Shop'],
      ['rank', '6. Friends Ranking & Liga'],
      ['profile', '7. Profil & Statistik'],
    ];
    root.innerHTML = `
      <div class="overview-grid">
        ${screens.map(([id, label]) => `
          <div class="overview-item">
            <div class="overview-label">${label}</div>
            ${renderPhoneFrame(id, { interactive: false })}
          </div>
        `).join('')}
      </div>
    `;
  }
}

document.addEventListener('click', (e) => {
  const target = e.target.closest('[data-view-mode], [data-action]');
  if (!target) return;

  if (target.dataset.viewMode) {
    state.viewMode = target.dataset.viewMode;
    document.querySelectorAll('[data-view-mode]').forEach((b) =>
      b.classList.toggle('active', b.dataset.viewMode === state.viewMode)
    );
    render();
    return;
  }

  const action = target.dataset.action;
  if (action === 'go-screen') {
    state.screen = target.dataset.screen;
    state.activeSheet = null;
    render();
  } else if (action === 'toggle-auth') {
    state.authRegister = !state.authRegister;
    render();
  } else if (action === 'login') {
    state.screen = state.authRegister ? 'onboarding' : 'home';
    render();
  } else if (action === 'pick-species') {
    state.species = target.dataset.species;
    state.petName = SPECIES_INFO[state.species].name;
    document.getElementById('demo-species').value = state.species;
    render();
  } else if (action === 'drink') {
    const ml = Number(target.dataset.ml);
    state.consumedWaterMl += ml;
    const hydMission = state.missions.find((m) => m.id === 'm1');
    if (hydMission) {
      hydMission.progress = Math.min(hydMission.target, state.consumedWaterMl);
    }
    showToast(`+${ml} ml cairan tercatat!`);
  } else if (action === 'feed-scope') {
    state.feedScope = target.dataset.scope;
    render();
  } else if (action === 'toggle-kudos') {
    e.stopPropagation();
    const p = state.posts.find((x) => x.id === target.dataset.id);
    if (p) {
      p.liked = !p.liked;
      p.kudos += p.liked ? 1 : -1;
      render();
    }
  } else if (action === 'open-post') {
    state.activeSheet = { type: 'post', id: target.dataset.id };
    render();
  } else if (action === 'send-comment') {
    const input = document.getElementById('comment-input');
    const p = state.posts.find((x) => x.id === target.dataset.id);
    if (p && input && input.value.trim()) {
      p.comments.push({ name: state.displayName, time: 'baru saja', body: input.value.trim() });
      render();
    }
  } else if (action === 'set-sport') {
    state.trackSport = target.dataset.sport;
    render();
  } else if (action === 'cycle-mystery-km') {
    const opts = [2, 3, 5, 10];
    state.mysteryDistanceKm = opts[(opts.indexOf(state.mysteryDistanceKm) + 1) % opts.length];
    render();
  } else if (action === 'spin-mystery') {
    state.mysteryRouteActive = true;
    state.mysteryCheckpointsClaimed = 0;
    showToast(`Rute Misteri ${state.mysteryDistanceKm} km dibuat!`);
  } else if (action === 'start-track') {
    state.trackRecording = true;
    state.trackPaused = false;
    clearInterval(trackTimer);
    trackTimer = setInterval(() => {
      if (state.trackRecording && !state.trackPaused) {
        state.trackSec += 1;
        state.trackDistanceM += 4;
        if (state.screen === 'track') render();
      }
    }, 1000);
    render();
  } else if (action === 'pause-track') {
    state.trackPaused = !state.trackPaused;
    render();
  } else if (action === 'finish-track') {
    state.trackRecording = false;
    clearInterval(trackTimer);
    state.sweatDebtMl += 320;
    state.fogOpenPct += 0.6;
    state.activeSheet = { type: 'publish' };
    render();
  } else if (action === 'open-publish') {
    state.activeSheet = { type: 'publish' };
    render();
  } else if (action === 'submit-publish') {
    const cap = document.getElementById('publish-caption')?.value || 'Latihan selesai!';
    state.posts.unshift({
      id: `p_${Date.now()}`,
      displayName: state.displayName,
      username: state.username,
      streak: state.streakDays,
      sport: state.trackSport.toUpperCase(),
      distanceM: state.trackDistanceM,
      durationSec: state.trackSec,
      paceSecKm: 345,
      sweatMl: 420,
      visibility: 'public',
      timeAgo: 'baru saja',
      caption: cap,
      kudos: 1,
      liked: true,
      comments: [],
    });
    state.activeSheet = null;
    state.screen = 'feed';
    showToast('Aktivitas berhasil diposting ke Feed Publik!');
  } else if (action === 'open-story') {
    state.activeSheet = { type: 'story' };
    render();
  } else if (action === 'story-accent') {
    state.storyAccent = target.dataset.hex;
    render();
  } else if (action === 'claim-mission') {
    const m = state.missions.find((x) => x.id === target.dataset.id);
    if (m && !m.claimed) {
      m.claimed = true;
      state.xp += m.xp;
      state.coins += m.coins;
      showToast(`+${m.xp} XP & +${m.coins} Koin diklaim!`);
    }
  } else if (action === 'buy-item') {
    const item = state.shop.find((x) => x.id === target.dataset.id);
    if (item) {
      if (state.coins < item.price) {
        showToast('Koin belum cukup!');
      } else {
        state.coins -= item.price;
        item.owned += 1;
        if (item.id === 's1') state.shields += 1;
        showToast(`${item.name} berhasil dibeli!`);
      }
    }
  } else if (action === 'rank-period') {
    state.rankPeriod = target.dataset.period;
    render();
  } else if (action === 'rank-metric') {
    state.rankMetric = target.dataset.metric;
    render();
  } else if (action === 'stats-period') {
    state.statsPeriod = target.dataset.period;
    render();
  } else if (action === 'open-add-friend') {
    state.activeSheet = { type: 'addFriend' };
    render();
  } else if (action === 'open-invite-duo') {
    state.activeSheet = { type: 'inviteDuo' };
    render();
  } else if (action === 'close-sheet') {
    state.activeSheet = null;
    render();
  } else if (action === 'toast') {
    showToast(target.dataset.msg);
  } else if (action === 'toast-close') {
    state.activeSheet = null;
    showToast(target.dataset.msg);
  }
});

document.getElementById('demo-species').addEventListener('change', (e) => {
  state.species = e.target.value;
  state.petName = SPECIES_INFO[state.species].name;
  render();
});

document.getElementById('demo-stage').addEventListener('change', (e) => {
  const days = Number(e.target.value);
  state.streakDays = days;
  state.longestStreak = days;
  render();
});

document.getElementById('demo-reset').addEventListener('click', () => {
  clearInterval(trackTimer);
  state = createInitialState();
  document.getElementById('demo-species').value = state.species;
  document.getElementById('demo-stage').value = String(state.streakDays);
  render();
});

render();
