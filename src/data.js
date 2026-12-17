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

