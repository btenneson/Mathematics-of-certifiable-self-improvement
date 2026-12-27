const search=document.querySelector('#search');
const groups=[...document.querySelectorAll('.group')];
const papers=[...document.querySelectorAll('.paper')];
document.querySelector('#controls').hidden=false;
function filter(){const q=search.value.trim().toLowerCase().split(/\s+/).filter(Boolean);let n=0;for(const paper of papers){const group=paper.closest('.group');const text=(paper.textContent+' '+group.querySelector('.group-header').textContent).toLowerCase();paper.hidden=!q.every(t=>text.includes(t));if(!paper.hidden)n++;}for(const group of groups)group.hidden=![...group.querySelectorAll('.paper')].some(p=>!p.hidden);document.querySelector('#result-count').textContent=n+' of '+papers.length+' companion papers'+(n===0?' — try a broader search.':'');}
search.addEventListener('input',filter);document.querySelectorAll('.topic-nav a').forEach(a=>a.addEventListener('click',()=>{if(search.value){search.value='';filter();}}));filter();
