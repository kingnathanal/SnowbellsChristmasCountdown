const test = require('node:test');
const assert = require('node:assert/strict');
const vm = require('node:vm');
const html = require('node:fs').readFileSync(require.resolve('../index.html'), 'utf8');
const block = (a,b) => html.slice(html.indexOf(a),html.indexOf(b,html.indexOf(a)));
function setup(native) {
  const events = {}, messages = [];
  const context = vm.createContext({
    window: {snowbellsNativeAudio:native,addEventListener:(name,f)=>events[name]=f},
    nativeApp: {postMessage:m=>messages.push(m)}, document:{hidden:false}
  });
  const run = code=>vm.runInContext(code,context);
  run(block('let audio,bus','function jingle()'));
  return {run,events,messages};
}
test('native notes wrap to eight pitches and distinguish music from effects',()=>{
  const {run,messages}=setup(true);
  run('tone(10); tone(7,.65,true); document.hidden=true; tone(1)');
  assert.deepEqual(messages.map(m=>[m.pitch,m.music]),[[2,false],[7,true]]);
});
test('older app builds retain Web Audio and retry interrupted contexts',()=>{
  const {run,messages}=setup(false);
  run(`let resumes=0; window.AudioContext=class {};
    audio={state:'interrupted',resume(){resumes++;return Promise.resolve()},
      createOscillator(){return {frequency:{},connect(){},start(){},stop(){}}},
      createGain(){return {gain:{setValueAtTime(){},linearRampToValueAtTime(){},
        exponentialRampToValueAtTime(){}},connect(){}}}};
    tone(0)`);
  assert.equal(run('resumes'),1);
  assert.equal(messages.length,0);
});
test('disconnect pauses music and cancels post-celebration playback',()=>{
  const {run,events}=setup(true);
  run(`let musicTimer=1,wasPlaying=true;loop=1;
    const $=()=>({click(){loop=0}});
    const setCarol=()=>musicTimer=0;`);
  run(block("window.addEventListener('snowbells-disconnect'", "$('again').onclick"));
  events['snowbells-disconnect']();
  assert.ok(run('!loop&&!musicTimer&&!wasPlaying'));
});
