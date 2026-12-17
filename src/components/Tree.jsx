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
