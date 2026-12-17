(async()=>{
const sleep=ms=>new Promise(r=>setTimeout(r,ms));
const mark=n=>window.webkit.messageHandlers.snowbells.postMessage("shot"+n);
try{
await sleep(2400);
nickname.value="Holly";$('startProfile').click();
$('decorate').click();
const tree=[1,0,3,2,4,0,5,19,3,0,4,5,2,1,0];
for(let i=0;i<tree.length;i++){colorIndex=Math.floor(tree[i]/6);selectToy(tree[i]%6);hang(i)}
colorIndex=0;selectToy(1);updatePalette();
$('finishTree').click();
await sleep(1800);mark(1);await sleep(4500);
$('decorate').click();await sleep(900);mark(2);await sleep(4500);
$('finishTree').click();$('play').click();
function stroke(points,build=false){
 const [x,y]=points[0];roll={x,y,r:9,id:1};
 for(const [offsetX,offsetY] of points)trace({offsetX,offsetY,pointerId:1});
 roll=null;
}
for(const x of [0.2,0.5,0.8]){
 let y=H*(x===.5?.77:.72);
 let path=[];for(let i=0;i<=24;i++)path.push([W*x+36*Math.sin(i*Math.PI/4),y+36*(Math.cos(i*Math.PI/4)-1)]);
 stroke(path);
}
$('mode').click();
const u=Math.min(W*.29,H*.17),cx=W/2,cy=.31*H;
function star(x,y,r){stroke(Array.from({length:11},(_,i)=>[x+r*(i%2?.46:1)*Math.sin(i*Math.PI/5),y-r*(i%2?.46:1)*Math.cos(i*Math.PI/5)]))}
star(cx,cy,u);star(.15*W,.17*H,u*.29);star(.85*W,.17*H,u*.29);
await sleep(1350);mark(3);await sleep(4500);
$('play').click();$('hello').click();$('previewJoy').click();
await sleep(4260);mark(4);await sleep(4000);
endShow();$('wishes').click();
for(const item of ['A shiny red sled','A new storybook','Snow on Christmas morning']){
 const el=document.querySelector('#popup input');el.value=item;el.form.requestSubmit();el.blur()
}
await sleep(1500);mark(5);
}catch(e){mark('Error '+e.message+' '+e.stack)}
})();
