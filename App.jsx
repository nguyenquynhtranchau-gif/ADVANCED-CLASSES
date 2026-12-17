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
