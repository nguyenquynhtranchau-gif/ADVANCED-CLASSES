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
