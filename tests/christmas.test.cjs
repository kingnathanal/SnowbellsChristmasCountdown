const test = require('node:test');
const assert = require('node:assert/strict');
const vm = require('node:vm');
const html = require('node:fs').readFileSync(require.resolve('../index.html'), 'utf8');
const extract = (start, end) => html.slice(html.indexOf(start),html.indexOf(end,html.indexOf(start)));
function calendar() {
  const clock = Array.from({length:4},()=>({}));
  const heading = {textContent:'Christmas Countdown'};
  const morning = {open:false,dataset:{}};
  const state = {
    clock,heading,morning,shows:0,playing:false,roll:null,family:{started:true},
    document:{hidden:false,querySelector:selector=>selector==='h1'?heading:null,querySelectorAll:()=>clock},
    $:()=>({hidden:true}),
    startShow(preview){state.shows++;morning.open=true;morning.dataset.preview=String(preview)},
    endShow(){morning.open=false}
  };
  vm.runInNewContext("let seenDay='';"+extract('function tick(', 'const colors=')+
    extract('function checkChristmas(', 'function burst('),state);
  return state;
}
test('local midnight starts one show, December 26 rolls over',()=>{
  const s=calendar();
  s.tick(new Date(2026,11,24,23,59,59));
  assert.equal(s.clock[3].textContent,'01');
  assert.equal(s.shows,0);
  s.tick(new Date(2026,11,25));
  assert.equal(s.shows,1);
  assert.ok(s.clock.every(el=>el.textContent==='00'));
  assert.match(s.heading.innerHTML,/Merry/);
  s.tick(new Date(2026,11,26));
  assert.equal(s.morning.open,false);
  assert.equal(s.clock[0].textContent,'364');
});
test('opening late works, dismissal prevents repeat, preview remains independent',()=>{
  const s=calendar();
  s.startShow(true);
  s.tick(new Date(2026,11,24));
  assert.ok(s.morning.open);
  s.endShow();
  s.tick(new Date(2026,11,25,12));
  s.endShow();
  s.tick(new Date(2026,11,25,13));
  assert.equal(s.shows,2);
});
test('defer while hidden or in Snow Play',()=>{
  const s=calendar(),now=new Date(2026,11,25);
  s.document.hidden=true;s.tick(now);
  s.document.hidden=false;s.playing=true;s.tick(now);
  assert.equal(s.shows,0);
  s.playing=false;s.tick(now);
  assert.equal(s.shows,1);
});
