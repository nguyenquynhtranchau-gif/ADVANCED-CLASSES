import { LEVELS, TOPICS, LESSONS } from './data.js'
export const lv = id => LEVELS.find(l => l.id === id)
export const tp = id => TOPICS.find(t => t.id === id)
export const of = id => LESSONS.filter(x => x.level === id).sort((a, b) => a.unit - b.unit)
export const done = a => a.filter(x => x.url).length
export const byTopic = (t, l) => LESSONS.filter(x => x.level === l && x.topics.includes(t)).sort((a, b) => a.unit - b.unit)
export const bookOf = (c, id) => c.books.find(b => b.level === id)
