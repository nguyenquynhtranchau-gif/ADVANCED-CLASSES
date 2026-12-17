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
