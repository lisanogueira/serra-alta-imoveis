import { useState } from 'react';
import type { Property } from './data';

// Plantas ILUSTRATIVAS, desenhadas a partir de quartos, suítes e área do imóvel.
// Não são as plantas oficiais: servem para o cliente visualizar a distribuição.

type Room = { x: number; y: number; w: number; h: number; name: string; kind?: 'wet' | 'out' | 'pool' | 'main' };
type Plan = { label: string; note: string; area?: number; rooms: Room[] };

const W = 640, H = 420, M = 20;

function bedroomsRow(n: number, suites: number, y: number, h: number): Room[] {
  const rooms: Room[] = [];
  if (n === 0) return rooms;
  const cw = (W - 2 * M) / n;
  for (let i = 0; i < n; i++) {
    const x = M + i * cw;
    const suite = i < suites;
    const name = suite ? (i === 0 ? 'Suíte master' : `Suíte ${i + 1}`) : `Quarto ${i + 1}`;
    if (suite) {
      const bh = Math.min(70, h * 0.38);
      rooms.push({ x, y, w: cw, h: h - bh, name, kind: i === 0 ? 'main' : undefined });
      rooms.push({ x, y: y + h - bh, w: cw * 0.6, h: bh, name: 'Banho', kind: 'wet' });
      rooms.push({ x: x + cw * 0.6, y: y + h - bh, w: cw * 0.4, h: bh, name: 'Closet' });
    } else rooms.push({ x, y, w: cw, h, name });
  }
  return rooms;
}

function socialRow(y: number, h: number, opts: { lavabo: boolean; varanda: boolean; pool: boolean; lareira: boolean }): Room[] {
  const inner = W - 2 * M;
  const vh = opts.varanda ? 64 : 0;
  const rh = h - vh;
  const rooms: Room[] = [
    { x: M, y, w: inner * 0.52, h: rh, name: opts.lareira ? 'Estar e jantar · lareira' : 'Estar e jantar', kind: 'main' },
    { x: M + inner * 0.52, y, w: inner * 0.28, h: rh, name: 'Cozinha' },
  ];
  if (opts.lavabo) {
    rooms.push({ x: M + inner * 0.8, y, w: inner * 0.2, h: rh * 0.5, name: 'Lavabo', kind: 'wet' });
    rooms.push({ x: M + inner * 0.8, y: y + rh * 0.5, w: inner * 0.2, h: rh * 0.5, name: 'Serviço', kind: 'wet' });
  } else rooms.push({ x: M + inner * 0.8, y, w: inner * 0.2, h: rh, name: 'Banho social', kind: 'wet' });
  if (opts.varanda) {
    if (opts.pool) {
      rooms.push({ x: M, y: y + rh, w: inner * 0.55, h: vh, name: 'Varanda gourmet', kind: 'out' });
      rooms.push({ x: M + inner * 0.55, y: y + rh, w: inner * 0.45, h: vh, name: 'Piscina', kind: 'pool' });
    } else rooms.push({ x: M, y: y + rh, w: inner, h: vh, name: 'Varanda', kind: 'out' });
  }
  return rooms;
}

function housePlans(p: Property): Plan[] {
  const beds = p.bedrooms ?? 2, suites = Math.min(p.suites ?? 0, beds);
  const tags = (p.tags.join(' ') + ' ' + p.description).toLowerCase();
  const opts = { lavabo: beds >= 3, varanda: true, pool: tags.includes('piscina'), lareira: tags.includes('lareira') };
  const note = 'Planta ilustrativa, fora de escala.';
  if (beds <= 3) {
    return [{ label: 'Planta', note, area: p.area ?? undefined, rooms: [...bedroomsRow(beds, suites, M, 170), ...socialRow(M + 170, H - 2 * M - 170, opts)] }];
  }
  // Mais de 3 quartos: térreo social + pavimento superior com os quartos (até 6 desenhados).
  const shown = Math.min(beds, 6), up = Math.min(shown, 4), down = shown - up;
  const supUp = Math.min(suites, up), supDown = Math.min(Math.max(suites - up, 0), down);
  const terreo: Room[] = down > 0
    ? [...socialRow(M, 230, opts), ...bedroomsRow(down, supDown, M + 230, H - 2 * M - 230)]
    : socialRow(M, H - 2 * M, opts);
  const extra = beds > shown ? ` Mostrando ${shown} de ${beds} quartos.` : '';
  return [
    { label: 'Térreo', note: note + extra, rooms: terreo },
    { label: 'Pavimento superior', note: note + extra, rooms: [...bedroomsRow(up, supUp, M, 250), { x: M, y: M + 250, w: (W - 2 * M) * 0.6, h: H - 2 * M - 250, name: 'Sala íntima', kind: 'main' }, { x: M + (W - 2 * M) * 0.6, y: M + 250, w: (W - 2 * M) * 0.4, h: H - 2 * M - 250, name: 'Varanda', kind: 'out' }] },
  ];
}

function launchPlans(): Plan[] {
  const note = 'Planta ilustrativa. Peça as plantas oficiais ao corretor.';
  const inner = W - 2 * M;
  return [
    { label: 'Studio', note, rooms: [
      { x: M, y: M, w: inner * 0.62, h: 250, name: 'Estar e dormitório', kind: 'main' },
      { x: M + inner * 0.62, y: M, w: inner * 0.38, h: 140, name: 'Cozinha americana' },
      { x: M + inner * 0.62, y: M + 140, w: inner * 0.38, h: 110, name: 'Banho', kind: 'wet' },
      { x: M, y: M + 250, w: inner, h: H - 2 * M - 250, name: 'Varanda', kind: 'out' }] },
    { label: '1 quarto', note, rooms: [...bedroomsRow(1, 1, M, 170), ...socialRow(M + 170, H - 2 * M - 170, { lavabo: false, varanda: true, pool: false, lareira: false })] },
    { label: '2 quartos', note, rooms: [...bedroomsRow(2, 1, M, 170), ...socialRow(M + 170, H - 2 * M - 170, { lavabo: false, varanda: true, pool: false, lareira: false })] },
    { label: 'Cobertura duplex', note, rooms: [...bedroomsRow(2, 2, M, 160), ...socialRow(M + 160, 150, { lavabo: true, varanda: false, pool: false, lareira: false }), { x: M, y: M + 310, w: inner * 0.6, h: H - 2 * M - 310, name: 'Terraço com vista', kind: 'out' }, { x: M + inner * 0.6, y: M + 310, w: inner * 0.4, h: H - 2 * M - 310, name: 'Spa / deck', kind: 'pool' }] },
  ];
}

const fill = { main: '#e7efe1', wet: '#e3edf2', out: '#f3ecd9', pool: '#cfe6ee' } as const;

function PlanSvg({ plan }: { plan: Plan }) {
  return (
    <svg viewBox={`0 0 ${W} ${H}`} role="img" aria-label={`${plan.label}: ${plan.rooms.map(r => r.name).join(', ')}`} className="sa-plan-svg">
      <rect x={M - 6} y={M - 6} width={W - 2 * M + 12} height={H - 2 * M + 12} fill="none" stroke="#16352a" strokeWidth="6" rx="2" />
      {plan.rooms.map((r, i) => {
        const fs = Math.max(10, Math.min(15, r.w / (r.name.length * 0.62)));
        return (
          <g key={i}>
            <rect x={r.x} y={r.y} width={r.w} height={r.h} fill={r.kind ? fill[r.kind] : '#fbfaf6'} stroke="#16352a" strokeWidth="2" strokeDasharray={r.kind === 'out' ? '6 5' : undefined} />
            {r.kind === 'pool' && <path d={`M${r.x + 12} ${r.y + r.h / 2 + 10} q10 -8 20 0 t20 0 t20 0`} fill="none" stroke="#5b97ad" strokeWidth="2" />}
            <text x={r.x + r.w / 2} y={r.y + r.h / 2} textAnchor="middle" dominantBaseline="middle" fontSize={fs} fontFamily="DM Sans, sans-serif" fontWeight="600" fill="#16352a">{r.name}</text>
          </g>
        );
      })}
    </svg>
  );
}

export function Plantas({ property }: { property: Property }) {
  const plans = property.launch ? launchPlans() : housePlans(property);
  const [i, setI] = useState(0);
  const plan = plans[Math.min(i, plans.length - 1)];
  return (
    <section className="sa-prop-sec sa-plantas">
      <h2>Plantas</h2>
      {plans.length > 1 && (
        <div className="sa-plan-tabs" role="tablist" aria-label="Escolha a planta">
          {plans.map((p, k) => <button key={p.label} role="tab" aria-selected={k === i} className={k === i ? 'on' : ''} onClick={() => setI(k)}>{p.label}</button>)}
        </div>
      )}
      <div className="sa-plan-card"><PlanSvg plan={plan} /></div>
      <p className="sa-plan-note">{plan.note}{property.area ? ` Área total informada: ${property.area} m².` : ''}</p>
    </section>
  );
}
