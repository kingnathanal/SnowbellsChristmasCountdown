const test=require('node:test');
const assert=require('node:assert/strict');
const vm=require('node:vm');
const html=require('node:fs').readFileSync(require.resolve('../index.html'),'utf8');
const source=html.slice(html.indexOf('const familyKey='),html.indexOf('// Christmas follows'));
function setup(){
  const db=new Map([['snowbells.profiles.v1',JSON.stringify({active:0,players:[
    {name:'Alice',wishes:['Doll'],tree:[4,...Array(14).fill(-1)]},{name:'Bob',wishes:[]}
  ]})]]);
  function open(){
    const ui=new Map();
    const $=id=>{
      if(!ui.has(id))ui.set(id,{close(){this.open=false}});
      return ui.get(id);
    };
    const localStorage={get length(){return db.size},key:i=>Array.from(db.keys())[i],
      getItem:key=>db.get(key)??null,setItem:(key,value)=>db.set(key,value)};
    const c=vm.createContext({slots:Array(15).fill(0),toys:Array(6),paints:Array(7),
      crypto:require('node:crypto').webcrypto,localStorage,$,popup:{querySelector:()=>({})},
      input:{},historyTree:[],storageOK:true,updatePalette(){},selectToy(){},drawTree(){},
      render(){},reset(){},draw(){}});
    const run=code=>vm.runInContext(code,c);
    run(source+';activate(family.active,false)');
    return run;
  }
  return open;
}
test('a stale tab switching players cannot erase wishes or newly added players',()=>{
  const open=setup(),a=open(),b=open();
  a("wishes.push('Skates');saveField('wishes',wishes)");
  a("mode='add';nickname.value='Carol';$('profileForm').onsubmit({preventDefault(){}})");
  b('activate(1)');
  const fresh=open();
  assert.equal(fresh('current().name'),'Bob');
  assert.equal(fresh("family.players[0].wishes.join()"),'Doll,Skates');
  assert.equal(fresh('family.players[2].name'),'Carol');
  assert.equal(fresh('family.players[0].tree[0]'),4);
});
test('parallel edits to distinct fields and players survive and sync without switching',()=>{
  const open=setup(),a=open(),b=open();
  a("saveField('wishes',['Sled'])");
  b("picks[0]=10;saveField('tree',picks);activate(1);saveField('name','Bobby')");
  a("onPlayerStorage({key:playerKey('legacy-0','tree')})");
  assert.equal(a('current().name'),'Alice');
  assert.equal(a('picks[0]'),10);
  assert.equal(a('wishes[0]'),'Sled');
  assert.equal(a('family.players[1].name'),'Bobby');
  assert.equal(open()('current().name'),'Bobby');
});
test('two tabs creating players do not overwrite each other',()=>{
  const open=setup(),a=open(),b=open();
  for(const [tab,name] of [[a,'C'],[b,'D']]){
    tab("mode='add';nickname.value='"+name+"';$('profileForm').onsubmit({preventDefault(){}})");
    tab("saveField('wishes',[current().name])");
  }
  assert.equal(open()("family.players.slice(2).map(p=>p.name+p.wishes[0]).sort().join()"),'CC,DD');
});
