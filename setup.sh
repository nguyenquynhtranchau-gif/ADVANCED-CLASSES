#!/usr/bin/env bash
# Chạy trong thư mục repo trống: bash setup.sh
set -e
mkdir -p "."
cat > "index.html" <<'__EOF__'
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Hub tài liệu khối Advanced</title>
<link rel="icon" href="/logo.png">
</head>
<body>
<div id="root"></div>
<script type="module" src="/src/main.jsx"></script>
</body>
</html>
__EOF__
mkdir -p "."
cat > "package.json" <<'__EOF__'
{
  "name": "hub-advanced",
  "private": true,
  "version": "1.0.0",
  "type": "module",
  "scripts": { "dev": "vite", "build": "vite build", "preview": "vite preview" },
  "dependencies": { "react": "^18.3.1", "react-dom": "^18.3.1" },
  "devDependencies": { "@vitejs/plugin-react": "^4.3.4", "vite": "^5.4.11" }
}
__EOF__
mkdir -p "src"
cat > "src/App.jsx" <<'__EOF__'
import { useEffect, useState } from 'react'
import { EXAMS } from './data.js'
import { lv } from './helpers.js'
import Tree from './components/Tree.jsx'
import { Home, Dest, Level, Classes, Cls, Exam, Topics, Topic, Search } from './components/Views.jsx'

const getHash = () => window.location.hash.slice(1) || 'home'

export default function App() {
  const [h, setH] = useState(getHash)
  const [q, setQ] = useState('')
  const [fc, setFc] = useState('')
  const [menu, setMenu] = useState(false)

  useEffect(() => {
    const f = () => { setH(getHash()); setQ(''); setFc(''); setMenu(false); window.scrollTo(0, 0) }
    window.addEventListener('hashchange', f)
    return () => window.removeEventListener('hashchange', f)
  }, [])

  let v
  if (q.trim()) v = <Search q={q.trim()} />
  else if (h === 'destination') v = <Dest />
  else if (h.startsWith('destination-') && lv(h.slice(12))) v = <Level id={h.slice(12)} fc={fc} setFc={setFc} />
  else if (h.startsWith('exam-') && EXAMS.some(e => e.id === h.slice(5))) v = <Exam id={h.slice(5)} />
  else if (h === 'classes') v = <Classes />
  else if (h.startsWith('class-')) v = <Cls id={h.slice(6)} />
  else if (h === 'topics') v = <Topics />
  else if (h.startsWith('topic-')) v = <Topic id={h.slice(6)} />
  else v = <Home />

  return (
    <>
      <header>
        <div className="hd wrap">
          <div className="brand">
            <span className="logo"><img src="/logo.png" alt="MTEC English Center" width="640" height="350" /></span>
            <div><h1>Hub tài liệu khối Advanced</h1><p>Bài đã chốt, xếp theo giáo trình và theo chuyên đề ngữ pháp</p></div>
          </div>
          <input id="q" type="search" placeholder="Tìm bài, chuyên đề, unit…" aria-label="Tìm kiếm" value={q} onChange={e => setQ(e.target.value)} />
        </div>
      </header>
      <div className="app">
        <div className="side">
          <button className="mbtn" aria-expanded={menu} aria-controls="tree" onClick={() => setMenu(m => !m)}>Mục lục</button>
          <Tree cur={h} show={menu} />
        </div>
        <main id="main">{v}</main>
      </div>
      <footer>Mỗi bài mới được khai báo một dòng trong src/data.js. Bài chưa có link hiện là “Chưa soạn”.</footer>
    </>
  )
}
__EOF__
mkdir -p "src/components"
cat > "src/components/Common.jsx" <<'__EOF__'
import { tp, lv } from '../helpers.js'

export const Crumb = ({ items }) => (
  <div className="crumb">
    {items.map(([t, h], i) => (
      <span key={i}>{i > 0 && ' › '}{h ? <a href={'#' + h}>{t}</a> : t}</span>
    ))}
  </div>
)

export const Go = ({ x, c }) =>
  x.url ? (
    <span>
      {x.draft && <><span className="draft">Bản nháp</span>{' '}</>}
      <a className="go" style={{ '--c': c }} href={x.url} target="_blank" rel="noopener">Mở bài</a>
    </span>
  ) : <span className="wait">Chưa soạn</span>

export const Chips = ({ x }) => (
  <div className="chips">
    {x.note && <span className="chip" style={{ background: 'var(--ex)', color: '#fff' }}>{x.note}</span>}
    {x.topics.map(t => <a key={t} className="chip" href={'#topic-' + t}>{tp(t)?.name}</a>)}
  </div>
)

export const Row = ({ x, title }) => {
  const L = lv(x.level)
  return (
    <div className="row" style={{ '--c': L.c }}>
      <div className="u"><small>Unit</small>{x.unit ?? ''}</div>
      <div><div className="t">{title ?? x.title}</div><Chips x={x} /></div>
      <Go x={x} c={L.c} />
    </div>
  )
}
__EOF__
mkdir -p "src/components"
cat > "src/components/Tree.jsx" <<'__EOF__'
import { useEffect, useState } from 'react'
import { LEVELS, TOPICS, CLASSES, EXAMS } from '../data.js'
import { of, done } from '../helpers.js'

const A = ({ cur, h, label, cls, c, n }) => (
  <a className={cls + (cur === h ? ' on' : '')} href={'#' + h}>
    {c && <span className="dot" style={{ '--c': c }} />}{label}{n != null && <span className="n">{n}</span>}
  </a>
)

function loadOpen() {
  try { return new Set(JSON.parse(localStorage.getItem('hubOpen') || '["materials"]')) } catch (e) { return new Set(['materials']) }
}

export default function Tree({ cur, show }) {
  const [open, setOpen] = useState(loadOpen)
  useEffect(() => {
    const anc = []
    if (cur.startsWith('destination')) anc.push('destination', 'materials')
    if (cur.startsWith('exam')) anc.push('exams', 'materials')
    if (cur.startsWith('class')) anc.push('classes')
    if (cur.startsWith('topic')) anc.push('topics')
    if (anc.some(k => !open.has(k))) setOpen(o => new Set([...o, ...anc]))
  }, [cur])
  useEffect(() => { try { localStorage.setItem('hubOpen', JSON.stringify([...open])) } catch (e) {} }, [open])

  const F = ({ id, label, cls, n, children }) => (
    <details className={cls} open={open.has(id)} onToggle={e => {
      const o = e.currentTarget.open
      setOpen(s => { const t = new Set(s); o ? t.add(id) : t.delete(id); return t.size === s.size && [...t].every(k => s.has(k)) ? s : t })
    }}>
      <summary><span className="chev" />{label}{n != null && <span className="n">{n}</span>}</summary>
      <div className="kids">{children}</div>
    </details>
  )

  return (
    <nav className={'tree' + (show ? ' show' : '')} id="tree" aria-label="Mục lục">
      <A cur={cur} h="home" label="Tổng quan" cls="" />
      <F id="materials" label="Materials" cls="top">
        <F id="destination" label="Destination" cls="">
          <A cur={cur} h="destination" label="Tổng quan Destination" cls="l2" />
          {LEVELS.map(l => <A key={l.id} cur={cur} h={'destination-' + l.id} label={l.name} cls="l2" c={l.c} n={`${done(of(l.id))}/${of(l.id).length}`} />)}
        </F>
        <F id="exams" label="Sửa đề chuyên Anh QH" cls="">
          {EXAMS.map(e => <A key={e.id} cur={cur} h={'exam-' + e.id} label={e.short} cls="l2" c="var(--ex)" n={e.items.length} />)}
        </F>
      </F>
      <F id="classes" label="Theo lớp" cls="top" n={CLASSES.length}>
        <A cur={cur} h="classes" label="Tất cả các lớp" cls="l2" />
        {CLASSES.map(c => <A key={c.id} cur={cur} h={'class-' + c.id} label={c.name} cls="l2" />)}
      </F>
      <F id="topics" label="Chuyên đề ngữ pháp" cls="top" n={TOPICS.length}>
        <A cur={cur} h="topics" label="Tất cả chuyên đề" cls="l2" n={TOPICS.length} />
        {TOPICS.map(t => <A key={t.id} cur={cur} h={'topic-' + t.id} label={t.name} cls="l2" />)}
      </F>
    </nav>
  )
}
__EOF__
mkdir -p "src/components"
cat > "src/components/Views.jsx" <<'__EOF__'
import { LEVELS, TOPICS, LESSONS, CLASSES, MILESTONES, EXAMS } from '../data.js'
import { lv, tp, of, done, byTopic, bookOf } from '../helpers.js'
import { Crumb, Go, Row } from './Common.jsx'

export function TopicGrid() {
  return (
    <>
      <div className="legend">
        {LEVELS.map(l => <span key={l.id}><i className="dot" style={{ '--c': l.c }} />{l.name}</span>)}
        <span>Vạch đậm = đã có bài soạn</span>
      </div>
      <div className="tg">
        {TOPICS.map(t => {
          const parts = LEVELS.map(l => ({ l, a: byTopic(t.id, l.id) })).filter(p => p.a.length)
          return (
            <a key={t.id} className="tc" href={'#topic-' + t.id}>
              <span className="tn"><span>{t.name}</span>
                <span className="lv">{LEVELS.map(l => <i key={l.id} style={{ '--c': l.c }} className={byTopic(t.id, l.id).some(x => x.url) ? 'has' : ''} title={l.name} />)}</span>
              </span>
              <span className="us">
                {parts.length ? parts.map(({ l, a }) => <span key={l.id} style={{ '--c': l.c }}><b>{l.name}</b> Unit {a.map(x => x.unit).join(', ')}</span>) : <span>Chưa có unit</span>}
              </span>
            </a>
          )
        })}
      </div>
    </>
  )
}

export function ClassGrid() {
  return (
    <div className="cgrid">
      {CLASSES.map(c => (
        <a key={c.id} className="cc" href={'#class-' + c.id}>
          <b>{c.name}</b>
          <span>{c.grade} · {c.entry}</span>
          <span>{c.books.length ? c.books.map(b => `Destination ${lv(b.level).name} ${b.part}`).join(', ') : 'Chưa ghi sách ngữ pháp'}</span>
        </a>
      ))}
    </div>
  )
}

export function Home() {
  return (
    <>
      <h2>Tổng quan</h2>
      <p className="lead">Chọn một cấp độ để xem các unit, hoặc mở một chuyên đề để xem cùng chủ điểm ở B1, B2 và C1&amp;C2.</p>
      <div className="shelf">
        {LEVELS.map(l => {
          const a = of(l.id), d = done(a)
          return (
            <a key={l.id} className="spine" style={{ '--c': l.c }} href={'#destination-' + l.id}>
              <div><small>Destination</small><br /><b>{l.name}</b></div>
              <div>
                <small>{l.units ? l.units + ' trong sách · ' : ''}{a.length ? `${d} / ${a.length} unit ngữ pháp đã có bài` : 'Chưa nhập danh sách unit'}</small>
                <div className="bar"><i style={{ width: (a.length ? d / a.length * 100 : 0) + '%' }} /></div>
              </div>
            </a>
          )
        })}
      </div>
      <h3 className="sec">Theo lớp Advanced</h3><ClassGrid />
      <h3 className="sec">Sửa đề chuyên Anh</h3>
      <div className="exams">
        {EXAMS.map(e => <a key={e.id} className="card" style={{ '--c': 'var(--ex)' }} href={'#exam-' + e.id}><b>{e.name}</b><span>{e.items.length ? e.items.length + ' đề' : 'Chưa có đề'}</span></a>)}
      </div>
      <h3 className="sec">Chuyên đề ngữ pháp</h3><TopicGrid />
    </>
  )
}

export function Dest() {
  return (
    <>
      <Crumb items={[['Materials', 'home'], ['Destination']]} />
      <h2>Destination</h2><p className="lead">Ba cuốn, ba cấp độ.</p>
      <div className="shelf">
        {LEVELS.map(l => (
          <a key={l.id} className="spine" style={{ '--c': l.c }} href={'#destination-' + l.id}>
            <div><small>{l.sub}</small><br /><b>{l.name}</b></div><small>{done(of(l.id))} bài đã có</small>
          </a>
        ))}
      </div>
    </>
  )
}

export function Level({ id, fc, setFc }) {
  const l = lv(id)
  const all = of(id)
  const cs = CLASSES.filter(c => bookOf(c, id))
  const cur = fc && cs.some(c => c.id === fc) ? fc : ''
  let a = all
  if (cur) { const b = bookOf(CLASSES.find(c => c.id === cur), id); a = a.filter(x => x.unit >= b.from && x.unit <= b.to) }
  return (
    <>
      <Crumb items={[['Materials', 'home'], ['Destination', 'destination'], [l.name]]} />
      <h2 style={{ color: l.c }}>{l.full}</h2>
      <p className="lead">{l.sub}. {l.units ? `Sách có ${l.units.replace('Unit ', 'unit ')}. ` : ''}{all.length ? `${done(all)} trên ${all.length} unit ngữ pháp đã có bài giảng.` : ''}</p>
      {cs.length > 0 && (
        <div className="fcs">
          <button className={'fc' + (cur ? '' : ' on')} onClick={() => setFc('')}>Tất cả</button>
          {cs.map(c => { const b = bookOf(c, id); return <button key={c.id} className={'fc' + (cur === c.id ? ' on' : '')} onClick={() => setFc(c.id)}>{c.name} · {b.part} (Unit {b.from}–{b.to})</button> })}
        </div>
      )}
      {a.length ? <div className="rows">{a.map(x => <Row key={x.level + x.unit} x={x} />)}</div>
        : <div className="empty">Chưa nhập danh sách unit của {l.full}. Các bài sẽ hiện ở đây khi được chốt.</div>}
    </>
  )
}

export function Classes() {
  return (
    <>
      <Crumb items={[['Lớp Advanced']]} />
      <h2>Theo lớp Advanced</h2>
      <p className="lead">Chọn lớp đang dạy để xem phần sách, các bài đã soạn, tài liệu đề và mốc đánh giá của lớp đó.</p>
      <ClassGrid />
    </>
  )
}

function Pacing({ a }) {
  const ph = [[1, 12], [13, 24], [25, 36], [37, 48]]
  const un = a.filter(x => !x.ss).length
  return (
    <>
      <h3 className="sec">Lộ trình 48 buổi và mốc đánh giá</h3>
      <div className="phases">
        {ph.map(([f, t], i) => {
          const m = MILESTONES[i], ls = a.filter(x => x.ss >= f && x.ss <= t)
          return (
            <div key={i} className="ph">
              <small>Buổi {f}–{t}</small><b>{m.name} · SS{m.ss}</b><div className="g">{m.goal}</div>
              {ls.length ? <ul>{ls.map(x => <li key={x.unit}>Unit {x.unit}: {x.title}</li>)}</ul> : <div className="none">Chưa xếp bài</div>}
            </div>
          )
        })}
      </div>
      {un > 0 && <p className="wait" style={{ whiteSpace: 'normal', marginTop: 8 }}>{un} bài chưa xếp vào buổi nào.</p>}
    </>
  )
}

export function Cls({ id }) {
  const c = CLASSES.find(x => x.id === id)
  if (!c) return <Classes />
  const all = []
  const books = c.books.map(b => {
    const L = lv(b.level), a = of(b.level).filter(x => x.unit >= b.from && x.unit <= b.to)
    all.push(...a)
    return (
      <div key={b.level + b.part}>
        <h3 className="sec" style={{ color: L.c }}>Destination {L.name} · {b.part} · Unit {b.from}–{b.to}</h3>
        {a.length ? <div className="rows">{a.map(x => <Row key={x.unit} x={x} />)}</div> : <div className="empty">Chưa có bài ngữ pháp nào trong khoảng unit này.</div>}
      </div>
    )
  })
  return (
    <>
      <Crumb items={[['Lớp Advanced', 'classes'], [c.name]]} />
      <h2>{c.name}</h2>
      <p className="lead">{c.grade} · Đầu vào: {c.entry}{c.goal ? `. Mục tiêu: ${c.goal}.` : ''}</p>
      {books.length ? books : <div className="empty">Guiding Pace chưa ghi sách ngữ pháp cho lớp này.</div>}
      {c.mats.length > 0 && (
        <>
          <h3 className="sec">Tài liệu đề và kĩ năng</h3>
          <ul className="mats">{c.mats.map((m, i) => <li key={i}>{m}</li>)}</ul>
          {c.exam && <p><a href={'#exam-' + c.exam}>Mở mục sửa đề tương ứng →</a></p>}
        </>
      )}
      {c.books.length > 0 && <Pacing a={all} />}
    </>
  )
}

export function Exam({ id }) {
  const e = EXAMS.find(x => x.id === id)
  return (
    <>
      <Crumb items={[['Materials', 'home'], ['Sửa đề chuyên Anh QH', 'home'], [e.short]]} />
      <h2>{e.name}</h2><p className="lead">Bài sửa đề, xếp theo thứ tự thêm vào.</p>
      {e.items.length ? (
        <div className="rows">
          {e.items.map((x, i) => (
            <div key={i} className="row" style={{ '--c': 'var(--ex)' }}>
              <div className="u">{i + 1}</div>
              <div><div className="t">{x.title}</div><div className="chips"><span className="chip">{x.note || ''}</span></div></div>
              <Go x={x} c="var(--ex)" />
            </div>
          ))}
        </div>
      ) : <div className="empty">Chưa có bài sửa đề nào. Khi chốt xong một đề, bài sẽ được thêm vào đây.</div>}
    </>
  )
}

export function Topics() {
  return (
    <>
      <Crumb items={[['Chuyên đề ngữ pháp']]} />
      <h2>Chuyên đề ngữ pháp</h2>
      <p className="lead">Mỗi chuyên đề gom các unit liên quan ở cả ba cuốn, để thấy độ khó tăng dần từ B1 lên C1&amp;C2.</p>
      <TopicGrid />
    </>
  )
}

export function Topic({ id }) {
  const t = tp(id)
  if (!t) return <Topics />
  const i = TOPICS.indexOf(t), p = TOPICS[i - 1], n = TOPICS[i + 1]
  return (
    <>
      <Crumb items={[['Chuyên đề ngữ pháp', 'topics'], [t.name]]} />
      <h2>{t.name}</h2><p className="lead">Cùng chủ điểm qua ba cấp độ.</p>
      <div className="cols">
        {LEVELS.map(l => {
          const a = byTopic(id, l.id)
          return (
            <div key={l.id} className="col" style={{ '--c': l.c }}>
              <h4>Destination {l.name}</h4>
              {a.length ? (
                <ul>{a.map(x => (
                  <li key={x.unit}>Unit {x.unit}: {x.url
                    ? <><a href={x.url} target="_blank" rel="noopener">{x.title}</a>{x.draft && <> <span className="draft">Bản nháp</span></>}</>
                    : <>{x.title} <span className="wait">· chưa soạn</span></>}</li>
                ))}</ul>
              ) : <div className="e">Chưa có bài</div>}
            </div>
          )
        })}
      </div>
      <p style={{ marginTop: 22, display: 'flex', justifyContent: 'space-between', gap: 12, flexWrap: 'wrap' }}>
        {p ? <a href={'#topic-' + p.id}>← {p.name}</a> : <span />}{n ? <a href={'#topic-' + n.id}>{n.name} →</a> : null}
      </p>
    </>
  )
}

export function Search({ q }) {
  const ql = q.toLowerCase()
  const hit = LESSONS.filter(x => (x.title + ' unit ' + x.unit + ' ' + lv(x.level).name + ' ' + x.topics.map(t => tp(t).name).join(' ')).toLowerCase().includes(ql))
  const th = TOPICS.filter(t => t.name.toLowerCase().includes(ql))
  const eh = EXAMS.flatMap(e => e.items.filter(x => (x.title + ' ' + e.name).toLowerCase().includes(ql)).map(x => ({ ...x, e })))
  const total = hit.length + th.length + eh.length
  return (
    <>
      <h2>Kết quả cho “{q}”</h2><p className="lead">{total} kết quả</p>
      {th.length > 0 && <div className="tg" style={{ marginBottom: 20 }}>{th.map(t => <a key={t.id} className="tc" href={'#topic-' + t.id}>Chuyên đề: {t.name}</a>)}</div>}
      {hit.length > 0 && <div className="rows">{hit.map(x => <Row key={x.level + x.unit} x={x} title={`${lv(x.level).name} · ${x.title}`} />)}</div>}
      {eh.map((x, i) => (
        <div key={i} className="row" style={{ '--c': 'var(--ex)' }}>
          <div className="u">Đề</div><div className="t">{x.title} <span className="wait">· {x.e.name}</span></div><Go x={x} c="var(--ex)" />
        </div>
      ))}
      {!total && <div className="empty">Không tìm thấy.</div>}
    </>
  )
}
__EOF__
mkdir -p "src"
cat > "src/data.js" <<'__EOF__'
export const LEVELS=[
 {id:'b1',name:'B1',full:'Destination B1',sub:'Pre-intermediate',units:'Unit 1–42',c:'var(--b1)'},
 {id:'b2',name:'B2',full:'Destination B2',sub:'Intermediate',c:'var(--b2)'},
 {id:'c1',name:'C1&C2',full:'Destination C1&C2',sub:'Advanced – Proficiency',c:'var(--c1)'}
];

// Chuyên đề ngữ pháp (dùng chung cho mọi cấp độ)
export const TOPICS=[
 ['present','Thì hiện tại'],['past','Thì quá khứ'],['perfect','Thì hoàn thành'],['future','Thì tương lai'],
 ['prep','Giới từ'],['passive','Câu bị động'],['nouns','Danh từ và mạo từ'],['pronouns','Đại từ'],
 ['relative','Mệnh đề quan hệ'],['modals','Động từ khuyết thiếu'],['questions','Câu hỏi'],
 ['compare','So sánh, so/such, too/enough'],['cond','Câu điều kiện và wish'],['reported','Câu tường thuật'],
 ['verbpat','V-ing và to V, tân ngữ'],['linking','Liên từ, both/either/neither'],['causative','Thể nhờ bảo (causative)']
].map(([id,name])=>({id,name}));

// Bài giảng: level, unit, tên bài, chuyên đề, link artifact (để trống = chưa soạn), draft:true = bản nháp chưa chốt
export const LESSONS=[
 {level:'b1',unit:1,title:'Present simple, present continuous, stative verbs',topics:['present'],url:'https://claude.ai/artifact/MTstp3Yj7UZBe9QnaJkLJU',note:'Có quiz về nhà'},
 {level:'b1',unit:2,title:'Past simple, past continuous, used to',topics:['past'],url:'https://claude.ai/artifact/A7mFav75SGhuPDf1iuFYh2'},
 {level:'b1',unit:4,title:'Present perfect simple, present perfect continuous',topics:['perfect','present'],url:'https://claude.ai/artifact/2SoRLGVz2zEo1Qhfn6Emxt'},
 {level:'b1',unit:5,title:'Past perfect simple, past perfect continuous',topics:['perfect','past'],url:'https://claude.ai/artifact/Fvd1nFAyn8DXhrNxeg8p6b'},
 {level:'b1',unit:7,title:'Future time (present continuous, will, be going to, present simple)',topics:['future'],url:'https://claude.ai/artifact/VTNSdSQL5di918MfaQxkaJ'},
 {level:'b1',unit:8,title:'Prepositions of time and place',topics:['prep'],url:'https://claude.ai/artifact/Ep2Miu2A5T4kGPHVmwSpnq'},
 {level:'b1',unit:10,title:'The passive 1',topics:['passive'],url:'https://claude.ai/artifact/6ihF4eGCD25hV1cn2DzMVv'},
 {level:'b1',unit:11,title:'The passive 2',topics:['passive'],url:'https://claude.ai/artifact/MDRzVDVNPmhCwp2suSRZP6'},
 {level:'b1',unit:13,title:'Countable and uncountable nouns',topics:['nouns'],url:'https://claude.ai/artifact/523wqqaQP7oQWXTo1ktbap'},
 {level:'b1',unit:14,title:'Articles',topics:['nouns'],url:'https://claude.ai/artifact/SY83TBbESEhRiHcSo9HGxq'},
 {level:'b1',unit:16,title:'Pronouns and possessive determiners',topics:['pronouns'],url:'https://claude.ai/artifact/2eZKUcNe3mhTZ9x6cDZ8gU'},
 {level:'b1',unit:17,title:'Relative clauses',topics:['relative'],url:'https://claude.ai/artifact/XF5S3RDYpeMhvwew5G7Q9Q'},
 {level:'b1',unit:19,title:'Modals 1: ability, permission, advice',topics:['modals'],url:'https://claude.ai/artifact/SPnkY5F446Sb4coh2TLEBt'},
 {level:'b1',unit:20,title:'Modals 2: obligation, probability, possibility',topics:['modals'],url:'https://claude.ai/artifact/K9aKduhJnHTYKAnYf6FfmE'},
 {level:'b1',unit:22,title:'Modals 3: the modal perfect',topics:['modals'],url:'https://claude.ai/artifact/7CKM2ZisWNHnJF3bfqsuA3'},
 {level:'b1',unit:23,title:'Questions, question tags, indirect questions',topics:['questions','reported'],url:'https://claude.ai/artifact/RK2eApzqBrbzsrjRyfibfF'},
 {level:'b1',unit:25,title:'So and such, too and enough',topics:['compare'],url:'https://claude.ai/artifact/7gU1TirSrYp3TeuxFeA7KN'},
 {level:'b1',unit:26,title:'Comparatives and superlatives',topics:['compare'],url:'https://claude.ai/artifact/JsXMP6AvNPWqNT1zbJyAaN'},
 {level:'b1',unit:28,title:'Conditionals 1 (zero, first, second)',topics:['cond'],url:'https://claude.ai/artifact/HWoqaKnvJFCePffP5SgcAj'},
 {level:'b1',unit:29,title:'Conditionals 2 (third)',topics:['cond'],url:'https://claude.ai/artifact/CnpsvUHQjn5NmKZbiPFAxG'},
 {level:'b1',unit:31,title:'Reported speech',topics:['reported'],url:'https://claude.ai/artifact/MV4zxEqQfEaefHxp8Nkrkx'},
 {level:'b1',unit:32,title:'Reported questions, orders, requests',topics:['reported'],url:'https://claude.ai/artifact/CcQGM4wDXLfDTf8VfpZnWR'},
 {level:'b1',unit:34,title:'Direct and indirect objects',topics:['verbpat'],url:'https://claude.ai/artifact/QwQYMrEp9pETQKRnw9zZVy'},
 {level:'b1',unit:35,title:'wish',topics:['cond'],url:'https://claude.ai/artifact/PwA3e1tzyu3hQf5hqScUvp'},
 {level:'b1',unit:37,title:'-ing and infinitive',topics:['verbpat'],url:'https://claude.ai/artifact/Y3DoMXECj76d2YV8zFDpfh'},
 {level:'b1',unit:38,title:'Both, either, neither, so, nor',topics:['linking'],url:'https://claude.ai/artifact/5jHDu5r5RDQXKa9sErk4sU'},
 {level:'b1',unit:40,title:'Connectives',topics:['linking'],url:'https://claude.ai/artifact/UMNstM1FrkRw2RqYAW4frM'},
 {level:'b1',unit:41,title:'The causative',topics:['causative'],url:'https://claude.ai/artifact/6V2Sm7W2cGYGNM9Ujs9mS1'}
];

// Lớp Advanced (theo syllabus 12/2026). books: phần sách dùng, from/to là số unit trong sách.
// Lớp nào Guiding Pace chưa điền thì để books/mats rỗng. exam = id đề chuyên trong EXAMS.
export const CLASSES=[
 {id:'adv5',name:'Advanced 5',grade:'Lớp 6',entry:'Đầu B1',books:[],mats:[]},
 {id:'adv6',name:'Advanced 6',grade:'Lớp 6-7',entry:'Đầu B1',goal:'Tham gia đội tuyển HSG trường, tiền chuyên Anh',
  books:[{level:'b1',part:'Part 2',from:22,to:42}],
  mats:['Đề HSG E7: 16 đề (cắt 20 đề từ tuyển tập 25 đề, 4 đề backup, 5 đề dùng cho assessment)','PET Trainer (6 đề) + PET Exam Trainer (2 đề đầu)','Viết-Nói: 4 topic Viết (paragraph) + 4 topic Nói']},
 {id:'adv7',name:'Advanced 7',grade:'Lớp 7',entry:'Cuối B1, đầu B2',books:[],mats:[]},
 {id:'adv8',name:'Advanced 8',grade:'Lớp 7-8',entry:'Cuối B1, đầu B2',goal:'Tham gia đội tuyển HSG trường, tiền chuyên Anh',
  books:[{level:'b2',part:'Part 2',from:15,to:28}],
  mats:['Đề FCE First 1, 2, 3 (10 đề)','Đề HSG TP + Tỉnh E8 (28 đề)','Viết-Nói: 8 topic Viết (essay) + 8 topic Nói']},
 {id:'adv9',name:'Advanced 9',grade:'Lớp 8',entry:'Cuối B2, đầu C1',goal:'Tham gia đội tuyển HSG trường, luyện thi chuyên Anh',
  books:[{level:'c1',part:'Part 1',from:1,to:12}],
  mats:['Đề FCE 1, 2, 3, 4 (10 đề)','Đề HSG E9 (14 đề)','Viết-Nói: 8 topic Viết (essay) + 8 topic Nói']},
 {id:'adv10',name:'Advanced 10',grade:'Lớp 8-9',entry:'Cuối B2, đầu C1',goal:'Tham gia đội tuyển HSG trường, luyện thi chuyên Anh',
  books:[{level:'c1',part:'Part 2',from:13,to:26}],
  mats:['Đề FCE Trainer 1 + 2','Đề HSG E9 (14 đề)','Viết-Nói: 8 topic Viết (essay) + 8 topic Nói']},
 {id:'adv11',name:'Advanced 11',grade:'Lớp 9 HK1',entry:'C1',books:[],mats:['20 đề Chuyên Anh 2025-2026'],exam:'qh2526'},
 {id:'adv12',name:'Advanced 12',grade:'Lớp 9 HK2',entry:'C1',books:[],mats:['20 đề Chuyên Anh 2026-2027'],exam:'qh2627'},
 {id:'adv12p',name:'Advanced 12+',grade:'Tăng tốc 3 tháng trước thi',entry:'Cuối C1, đầu C2',books:[],mats:['Đề chuyên 10','Tăng cường đăng ký làm mock test tại trung tâm']}
];

// Mốc đánh giá của khóa 48 buổi
export const MILESTONES=[
 {ss:12,name:'Mini 1',goal:'Kỳ vọng trên 80% tổng điểm'},
 {ss:24,name:'Mid-term',goal:'Kỳ vọng trên 70% tổng điểm'},
 {ss:36,name:'Mini 2',goal:'Kỳ vọng trên 70% tổng điểm'},
 {ss:48,name:'Final',goal:'Trên 65% tổng điểm để lên khóa'}
];
// Để xếp một bài vào lộ trình, thêm ss:số buổi vào dòng của bài trong LESSONS.

// Sửa đề chuyên Anh: mỗi đề một dòng {title, note, url}
export const EXAMS=[
 {id:'qh2526',short:'QH 25-26',name:'Sửa đề chuyên Anh QH 25-26',items:[]},
 {id:'qh2627',short:'QH 26-27',name:'Sửa đề chuyên Anh QH 26-27',items:[]}
];

__EOF__
mkdir -p "src"
cat > "src/helpers.js" <<'__EOF__'
import { LEVELS, TOPICS, LESSONS } from './data.js'
export const lv = id => LEVELS.find(l => l.id === id)
export const tp = id => TOPICS.find(t => t.id === id)
export const of = id => LESSONS.filter(x => x.level === id).sort((a, b) => a.unit - b.unit)
export const done = a => a.filter(x => x.url).length
export const byTopic = (t, l) => LESSONS.filter(x => x.level === l && x.topics.includes(t)).sort((a, b) => a.unit - b.unit)
export const bookOf = (c, id) => c.books.find(b => b.level === id)
__EOF__
mkdir -p "src"
cat > "src/index.css" <<'__EOF__'
@import url('https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;800&display=swap');
:root{color-scheme:light dark;
--bg:light-dark(#ffffff,#10141c);--ink:light-dark(#141a26,#eef1f6);--mute:light-dark(#5b6476,#9aa4b6);
--line:light-dark(#e3e6ec,#283040);--soft:light-dark(#f4f5f8,#171d28);
--top:light-dark(#16233f,#0b1222);--topink:#fff;
--b1:#e4572e;--b2:#2f6fde;--c1:#8a3ffc;--ex:#0e9f8e;}
:root[data-theme=light]{color-scheme:light}:root[data-theme=dark]{color-scheme:dark}
*{box-sizing:border-box;min-width:0}
body{margin:0;background:var(--bg);color:var(--ink);font:16px/1.55 "Be Vietnam Pro",system-ui,sans-serif;overflow-x:clip}
a{color:inherit}
button,input{font:inherit}
header{background:var(--top);color:var(--topink)}
.wrap{max-width:1240px;margin:0 auto;padding:0 20px}
.hd{display:flex;flex-wrap:wrap;gap:12px 16px;align-items:center;justify-content:space-between;padding:14px 20px}
.brand{display:flex;align-items:center;gap:14px}
.logo{background:#fff;border-radius:10px;padding:6px 10px;flex:none;display:flex;align-items:center}
.logo img{height:34px;width:auto;display:block}
@media(max-width:560px){.logo img{height:28px}.brand{gap:10px}.hd h1{font-size:22px}}
.hd h1{font-size:clamp(22px,3vw,30px);line-height:1.05;margin:0;font-weight:800}
.hd p{margin:6px 0 0;opacity:.75;font-size:15px}
#q{width:min(340px,100%);height:44px;border-radius:10px;border:1px solid #ffffff40;background:#ffffff14;color:#fff;padding:0 14px;font-size:16px}
#q::placeholder{color:#ffffffa0}
#q:focus-visible,button:focus-visible,a:focus-visible{outline:3px solid #ffb347;outline-offset:2px}
.app{display:grid;grid-template-columns:260px minmax(0,1fr);gap:28px;max-width:1240px;margin:0 auto;padding:24px 20px 60px}
.side{position:sticky;top:16px;align-self:start}
nav.tree{font-size:15px}
.tree summary{display:flex;align-items:center;gap:8px;min-height:40px;padding:6px 10px;border-radius:8px;cursor:pointer;list-style:none;font-weight:600}
.tree summary::-webkit-details-marker{display:none}
.tree summary:hover{background:var(--soft)}
.tree details.top>summary{font-size:13px;color:var(--mute);margin-top:12px}
.chev{width:8px;height:8px;border-right:2px solid currentColor;border-bottom:2px solid currentColor;transform:rotate(-45deg);transition:transform .15s;flex:none;margin-right:4px}
details[open]>summary>.chev{transform:rotate(45deg)}
.kids{padding-left:14px;border-left:1px solid var(--line);margin-left:14px}
.tree .l2{padding-left:10px}
.mbtn{display:none}
.tree a{display:flex;align-items:center;gap:10px;min-height:40px;padding:6px 10px;border-radius:8px;text-decoration:none}
.tree a:hover{background:var(--soft)}
.tree a.on{background:var(--soft);font-weight:600}
.dot{width:10px;height:10px;border-radius:50%;flex:none;background:var(--c,#999)}
.n{margin-left:auto;color:var(--mute);font-size:13px}
.mnav{display:none}
main h2{font-size:clamp(28px,3.6vw,40px);line-height:1.05;margin:0 0 6px}
.crumb{font-size:14px;color:var(--mute);margin-bottom:10px}
.crumb a{text-decoration:none}.crumb a:hover{text-decoration:underline}
.lead{color:var(--mute);margin:0 0 22px;max-width:70ch}
.shelf{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:14px;margin-bottom:28px}
.spine{display:flex;flex-direction:column;justify-content:space-between;min-height:210px;padding:20px;border-radius:14px;background:var(--c);color:#fff;text-decoration:none;transition:transform .15s}
.spine:hover{transform:translateY(-3px)}
.spine small{font-size:14px;opacity:.85}
.spine b{font-size:clamp(40px,6vw,64px);line-height:1;font-weight:800}
.bar{height:8px;border-radius:4px;background:#ffffff40;overflow:hidden;margin-top:10px}
.bar i{display:block;height:100%;background:#fff}
.sec{margin:34px 0 12px;font-size:22px}
.exams{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:14px}
.card{display:block;padding:18px 20px;border-radius:12px;border:1px solid var(--line);text-decoration:none;background:var(--bg)}
.card:hover{border-color:var(--c,var(--ink))}
.card b{display:block;font-size:18px}
.card span{color:var(--mute);font-size:14px}
.tg{display:grid;grid-template-columns:repeat(auto-fill,minmax(220px,1fr));gap:10px}
.tc{display:flex;flex-direction:column;gap:6px;padding:12px 14px;border-radius:10px;background:var(--soft);text-decoration:none;min-height:52px}
.tn{display:flex;align-items:center;gap:10px;font-weight:600}
.us{display:flex;flex-wrap:wrap;gap:4px 12px;font-size:13px;color:var(--mute)}
.us b{color:var(--c)}
.tc:hover{outline:2px solid var(--line)}
.lv{display:flex;gap:4px;margin-left:auto;flex:none}
.lv i{width:22px;height:8px;border-radius:4px;background:var(--line)}
.lv i.has{background:var(--c)}
.rows{border-top:1px solid var(--line)}
.row{display:grid;grid-template-columns:70px minmax(0,1fr) auto;gap:14px;align-items:center;padding:14px 4px;border-bottom:1px solid var(--line)}
.row .u{font-weight:800;font-size:22px;line-height:1.1;color:var(--c)}
.row .u small{display:block;font-size:11px;font-weight:500;color:var(--mute)}
.row .t{font-weight:600}
.chips{display:flex;flex-wrap:wrap;gap:6px;margin-top:4px}
.chip{font-size:13px;padding:2px 10px;border-radius:20px;background:var(--soft);text-decoration:none;color:var(--mute)}
.chip:hover{color:var(--ink)}
.go{display:inline-flex;align-items:center;min-height:44px;padding:0 16px;border-radius:10px;background:var(--c);color:#fff;font-weight:600;text-decoration:none;white-space:nowrap}
.draft{font-size:12px;font-weight:600;padding:2px 8px;border-radius:12px;border:1px dashed var(--mute);color:var(--mute);white-space:nowrap;margin-right:6px}
.wait{font-size:13px;color:var(--mute);white-space:nowrap}
.cols{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:14px}
.col{border-radius:12px;border:1px solid var(--line);overflow:hidden}
.col h4{margin:0;padding:12px 16px;background:var(--c);color:#fff;font-size:16px}
.col ul{list-style:none;margin:0;padding:6px 0}
.col li{padding:10px 16px;border-bottom:1px solid var(--line);font-size:15px}
.col li:last-child{border-bottom:0}
.col li a{font-weight:600}
.col .e{padding:14px 16px;color:var(--mute);font-size:14px}
.empty{padding:28px;border:2px dashed var(--line);border-radius:12px;color:var(--mute);text-align:center}
.legend{display:flex;flex-wrap:wrap;gap:16px;font-size:14px;color:var(--mute);margin:-8px 0 14px}
.legend span{display:flex;align-items:center;gap:6px}
button.fc{min-height:44px;padding:0 16px;border-radius:22px;border:1px solid var(--line);background:var(--bg);color:var(--ink);cursor:pointer}
button.fc.on{background:var(--ink);color:var(--bg);border-color:var(--ink)}
.fcs{display:flex;flex-wrap:wrap;gap:8px;margin:0 0 16px}
.mats{margin:0;padding-left:20px}.mats li{margin:4px 0}
.phases{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:10px}
.ph{border:1px solid var(--line);border-radius:12px;padding:14px;background:var(--soft)}
.ph small{color:var(--mute);font-size:13px}
.ph b{display:block;font-size:17px}
.ph .g{font-size:13px;color:var(--mute);margin:2px 0 10px}
.ph ul{margin:0;padding-left:18px;font-size:14px}
.ph .none{font-size:13px;color:var(--mute)}
.cgrid{display:grid;grid-template-columns:repeat(auto-fill,minmax(230px,1fr));gap:10px}
.cc{display:block;padding:14px 16px;border-radius:12px;border:1px solid var(--line);text-decoration:none}
.cc:hover{border-color:var(--ink)}
.cc b{display:block;font-size:17px}.cc span{display:block;font-size:13px;color:var(--mute)}
footer{border-top:1px solid var(--line);color:var(--mute);font-size:13px;padding:18px 20px;max-width:1240px;margin:0 auto}
@media(max-width:860px){
 .app{grid-template-columns:minmax(0,1fr);padding-top:12px}
 .side{position:static}
 .mbtn{display:flex;align-items:center;gap:8px;min-height:44px;padding:0 16px;border-radius:10px;border:1px solid var(--line);background:var(--soft);color:var(--ink);font-weight:600;cursor:pointer}
 nav.tree{display:none;margin-top:8px;padding:8px;border:1px solid var(--line);border-radius:12px}
 nav.tree.show{display:block}
 .cols{grid-template-columns:minmax(0,1fr)}
}
@media(max-width:860px){.phases{grid-template-columns:repeat(2,minmax(0,1fr))}}
@media(max-width:560px){
 .phases{grid-template-columns:minmax(0,1fr)}
 .shelf{grid-template-columns:minmax(0,1fr)}.spine{min-height:120px}
 .exams{grid-template-columns:minmax(0,1fr)}
 .row{grid-template-columns:52px minmax(0,1fr)}.row>:last-child{grid-column:2;justify-self:start}
}
@media(prefers-reduced-motion:reduce){.spine,.chev{transition:none}}
__EOF__
mkdir -p "src"
cat > "src/main.jsx" <<'__EOF__'
import React from 'react'
import { createRoot } from 'react-dom/client'
import App from './App.jsx'
import './index.css'

createRoot(document.getElementById('root')).render(<App />)
__EOF__
mkdir -p "."
cat > "vite.config.js" <<'__EOF__'
import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

export default defineConfig({ plugins: [react()] })
__EOF__
mkdir -p "."
cat > ".gitignore" <<'__EOF__'
node_modules
dist
__EOF__
mkdir -p public
base64 -d > public/logo.png <<'__EOF__'
iVBORw0KGgoAAAANSUhEUgAAAoAAAAFeCAYAAAAVEa7hAAAWfmNhQlgAABZ+anVtYgAAAB5qdW1k
YzJwYQARABCAAACqADibcQNjMnBhAAAAFlhqdW1iAAAAR2p1bWRjMm1hABEAEIAAAKoAOJtxA3Vy
bjpjMnBhOjk2NThkZjJmLTM5OTEtNDY2Mi05ODQwLWI5ZmRkMDZmZGJkOAAAAAOTanVtYgAAAClq
dW1kYzJhcwARABCAAACqADibcQNjMnBhLmFzc2VydGlvbnMAAAAAuGp1bWIAAABEanVtZGNib3IA
EQAQgAAAqgA4m3ETYzJwYS5pbmdyZWRpZW50LnYzAAAAABhjMnNobSOFin+cgXwhjZqlHHrifAAA
AGxjYm9yo2lkYzpmb3JtYXRpaW1hZ2UvcG5namluc3RhbmNlSUR4LHhtcDppaWQ6MjkwYTM1NDEt
NmQ5Zi00ZDhmLWE3MzUtYWM0MGE1ZDIwZGI4bHJlbGF0aW9uc2hpcGhwYXJlbnRPZgAAAeJqdW1i
AAAAQWp1bWRjYm9yABEAEIAAAKoAOJtxE2MycGEuYWN0aW9ucy52MgAAAAAYYzJzaFG6z2OWmlBN
Ap52j13OlIAAAAGZY2JvcqJnYWN0aW9uc4KiZmFjdGlvbmtjMnBhLm9wZW5lZGpwYXJhbWV0ZXJz
oWtpbmdyZWRpZW50c4GiY3VybHgtc2VsZiNqdW1iZj1jMnBhLmFzc2VydGlvbnMvYzJwYS5pbmdy
ZWRpZW50LnYzZGhhc2hYIEwe/AGqJJKk4OKTcchQIJyGpkb5hYDzhVrb5QHsKa+/pGZhY3Rpb254
HWNvbS5hbnRocm9waWMuY2xhdWRlLnByb3ZpZGVkanBhcmFtZXRlcnOheB9jb20uYW50aHJvcGlj
Lm9yaWdpbi1jb25maWRlbmNlZ3Vua25vd25rZGVzY3JpcHRpb254ZkNsYXVkZSBwcm92aWRlZCB0
aGlzIGZpbGUgYXQgdGhlIHJlcXVlc3Qgb2YgYSB1c2VyIGFuZCBtYXkgaGF2ZSBjcmVhdGVkIG9y
IG1vZGlmaWVkIHRoZSBmaWxlIGNvbnRlbnRzLm1zb2Z0d2FyZUFnZW50oWRuYW1lZkNsYXVkZXJh
bGxBY3Rpb25zSW5jbHVkZWT1AAAAyGp1bWIAAABAanVtZGNib3IAEQAQgAAAqgA4m3ETYzJwYS5o
YXNoLmRhdGEAAAAAGGMyc2hnDGVt8/z+cUBsXWzHTCMyAAAAgGNib3KlY2FsZ2ZzaGEyNTZjcGFk
TQAAAAAAAAAAAAAAAABkaGFzaFggZHIKQYrZoM+LJ90IqyA7+DxXRkSPe6DBL//ihhf6J89kbmFt
ZW5qdW1iZiBtYW5pZmVzdGpleGNsdXNpb25zgaJlc3RhcnQYIWZsZW5ndGgZFooAAAI+anVtYgAA
ACdqdW1kYzJjbAARABCAAACqADibcQNjMnBhLmNsYWltLnYyAAAAAg9jYm9ypWNhbGdmc2hhMjU2
aXNpZ25hdHVyZXhNc2VsZiNqdW1iZj0vYzJwYS91cm46YzJwYTo5NjU4ZGYyZi0zOTkxLTQ2NjIt
OTg0MC1iOWZkZDA2ZmRiZDgvYzJwYS5zaWduYXR1cmVqaW5zdGFuY2VJRHgseG1wOmlpZDo1ZGZh
ODY3Ny0zYjk5LTRjZjItYjE2ZS1kYjcyN2RmNWIyMjByY3JlYXRlZF9hc3NlcnRpb25zg6JjdXJs
eC1zZWxmI2p1bWJmPWMycGEuYXNzZXJ0aW9ucy9jMnBhLmluZ3JlZGllbnQudjNkaGFzaFggTB78
AaokkqTg4pNxyFAgnIamRvmFgPOFWtvlAewpr7+iY3VybHgqc2VsZiNqdW1iZj1jMnBhLmFzc2Vy
dGlvbnMvYzJwYS5hY3Rpb25zLnYyZGhhc2hYILXNasL2vAVbqFkh5NkzYcGOCemtYQJOB8lCAkYr
qOXfomN1cmx4KXNlbGYjanVtYmY9YzJwYS5hc3NlcnRpb25zL2MycGEuaGFzaC5kYXRhZGhhc2hY
IBW1LE/IOAo5e2beYSnZfHoFH1orueKjlctSdamzcAbDdGNsYWltX2dlbmVyYXRvcl9pbmZvo2Ru
YW1lb0FudGhyb3BpYyBGaWxlc2d2ZXJzaW9uZTEuMC4wa3NwZWNWZXJzaW9uZTIuNC4wAAAQOGp1
bWIAAAAoanVtZGMyY3MAEQAQgAAAqgA4m3EDYzJwYS5zaWduYXR1cmUAAAAQCGNib3LShFkCEqIB
JhghWQIKMIICBjCCAY2gAwIBAgIUQOWgCu7COdC+uIP6BkIFPWdVEwAwCgYIKoZIzj0EAwMwSTEX
MBUGA1UEChMOQW50aHJvcGljLCBQQkMxLjAsBgNVBAMTJUFudGhyb3BpYyBDb250ZW50IENyZWRl
bnRpYWxzIFJvb3QgQ0EwHhcNMjYwODA3MTg0MzU2WhcNMjgwODA2MTk0MzU2WjBEMRcwFQYDVQQK
Ew5BbnRocm9waWMsIFBCQzEpMCcGA1UEAxMgQW50aHJvcGljIENsYXVkZSBDb250ZW50IFNpZ25p
bmcwWTATBgcqhkjOPQIBBggqhkjOPQMBBwNCAASYegpry1AYBRTVNL1CpTlbROnY3dey+UrsF9C3
phYrATN3ZHf93Mo8RQN0KOUuOn19P4oWNFWe5n2/She9N7eTo1gwVjAOBgNVHQ8BAf8EBAMCB4Aw
FQYDVR0lBA4wDAYKKwYBBAGD6F4CATAMBgNVHRMBAf8EAjAAMB8GA1UdIwQYMBaAFM5R4gSBTmRb
I/jjxM+aPpzB11zCMAoGCCqGSM49BAMDA2cAMGQCMDFzHRSeAXrSy1WOzkbhPZ6Km2wGTmZ/2gK1
8k8BQGXyqz88Rdrz6CTX9flAnYNVxgIwcF9c3fVhqmJKpi+UhasNUMko69cyX6STPfta3Q8EjyzD
jzoyrol46FP6VFHhvUcJoWNwYWRZDZ4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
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
YII=
__EOF__
echo "Xong. Chạy: npm install && npm run build"
