/* CartaX · Ao volante: rotunda (versão da página de experiência).
   O mesmo simulador do protótipo (index.html), num ficheiro à parte e sem gravar nada na conta.
   Uso: CartaXVolante.montar(elemento, resultado => …) · CartaXVolante.comecar(1 ou 3) · CartaXVolante.parar() */
(function () {
"use strict";
const C={road:"#4a4e55",paint:"#ece8dc",red:"#d63d2f",amber:"#f2b634",ok:"#44a96d",grass:"#3c6b3f",you:"#5b9be6"};
let raiz=null,aoAcabar=()=>{};
function rr(c,x,y,w,h,r){c.beginPath();c.roundRect?c.roundRect(x,y,w,h,r):c.rect(x,y,w,h);c.fill()}
function drawCar(c,x,y,col,ang=0){
  c.save();c.translate(x,y);c.rotate(ang);c.fillStyle=col;rr(c,-13,-22,26,44,6);
  c.fillStyle="rgba(10,12,15,.6)";rr(c,-10,-14,20,9,2);c.fillStyle="rgba(10,12,15,.45)";rr(c,-10,10,20,6,2);
  c.restore();
}
const SW=360,SH=460,CX=180,CY=190,R_OUT=108,R_IN=80;
const D2R=Math.PI/180;
const SIM_TIPS={
 yield:["Ceder a passagem à entrada","À entrada da rotunda cedes a quem já circula nela. Trava antes da linha, olha para a esquerda e entra só quando houver espaço."],
 laneFirst:["Escolher a via certa para a saída","Para a 1.ª saída ficas sempre na via da direita. A via interior é para quem sai mais à frente."],
 missed:["Sair na saída certa","Não podes sair a partir da via interior. Depois de passares a saída anterior à tua, liga o pisca à direita e passa para a via exterior a tempo."],
 laneSig:["Sinalizar as mudanças de via","Cada mudança de via dentro da rotunda tem de ser sinalizada: pisca à esquerda para ir para dentro, pisca à direita para vir para fora."],
 exitSig:["Pisca à direita para sair","Para sair, liga o pisca à direita. Quem espera para entrar precisa de saber que vais sair."],
 early:["Pisca no momento certo","Ligaste o pisca à direita antes de passares a saída anterior à tua. Quem espera para entrar pode pensar que vais sair ali e avançar. Liga-o só depois de passares essa saída."],
 speed:["Velocidade até 30 km/h","Na rotunda circula devagar, até 30 km/h. As curvas são apertadas e há carros a entrar e a sair."]
};
let sim=null;
const btnHold=(id,key)=>{const b=document.getElementById(id);const on=e=>{e.preventDefault();if(sim)sim[key]=true;b.classList.add("on")},off=()=>{if(sim)sim[key]=false;b.classList.remove("on")};
  b.addEventListener("pointerdown",on);["pointerup","pointerleave","pointercancel"].forEach(ev=>b.addEventListener(ev,off))};
function intro(){
  raiz.innerHTML=`<div class="palco-jogo"><canvas id="sc" width="${SW}" height="${SH}" role="img" aria-label="Rotunda vista de cima, com o teu carro à entrada"></canvas>
   <span class="velocidade" id="kmh">0 km/h</span>
   <div class="tapa" id="ov"><div><h2>Conduz tu a rotunda</h2><p>O carro anda sozinho. Tu travas, aceleras, escolhes a via e ligas o pisca.</p><div class="dupla"><button class="bt pri" type="button" data-k="1">Sair na 1.ª saída</button><button class="bt pri" type="button" data-k="3">Sair na 3.ª saída</button></div></div></div></div>
  <div class="comandos">
   <button type="button" class="cmd" id="bl" aria-pressed="false">◀ Pisca</button><button type="button" class="cmd" id="br" aria-pressed="false">Pisca ▶</button>
   <button type="button" class="cmd" id="li">Via interior</button><button type="button" class="cmd" id="lo">Via exterior</button>
   <button type="button" class="cmd trava" id="bk">Travar</button><button type="button" class="cmd acel" id="gs">Acelerar</button>
  </div><p class="nota teclas">No computador: setas ← → para os piscas, ↓ trava, ↑ acelera, A via interior, D via exterior.</p>`;
  raiz.querySelectorAll("[data-k]").forEach(b=>b.onclick=()=>startSim(+b.dataset.k));
  sim={k:3,phase:"idle",t:0,x:CX+15,y:SH+60,v:0,blink:null,lane:"out",r:R_OUT,th:0,errs:new Set(),ai:[],msg:""};
  drawSim();
}
function startSim(k){
  document.getElementById("ov").hidden=true;
  const exitAng=-90+90*k;
  sim={k,exitAng,phase:"approach",t:0,last:performance.now(),x:CX+15,y:SH+70,v:70,blink:null,lane:"out",r:R_OUT,th:-78,blend:0,errs:new Set(),brake:false,gas:false,
    signalAtChange:true,changing:false,rightOnAt:null,passedPrev:false,laps:0,
    ai:[{th:-150,lane:R_OUT,w:0,col:"#c9c3b4"},{th:30,lane:R_OUT,w:0,col:"#a35b4a"},{th:160,lane:R_IN,w:0,col:"#6f7f95"}],
    msg:k===1?"Missão: sai na 1.ª saída":"Missão: sai na 3.ª saída",flash:0,flashCol:C.red,raf:0};
  const set=(side)=>{sim.blink=sim.blink===side?null:side;
    if(sim.blink==="R"&&sim.phase==="ring"&&!sim.passedPrev&&sim.k>1)flag("early");
    updBlink()};
  document.getElementById("bl").onclick=()=>set("L");
  document.getElementById("br").onclick=()=>set("R");
  document.getElementById("li").onclick=()=>changeLane("in");
  document.getElementById("lo").onclick=()=>changeLane("out");
  btnHold("bk","brake");btnHold("gs","gas");
  updBlink();
  const loop=now=>{if(!sim||sim.phase==="done")return;const dt=Math.min(.05,(now-sim.last)/1000);sim.last=now;stepSim(dt);drawSim();if(sim)sim.raf=requestAnimationFrame(loop)};
  sim.raf=requestAnimationFrame(loop);
}
function stopSim(){if(sim){cancelAnimationFrame(sim.raf);sim=null}}
function updBlink(){["bl","br"].forEach(id=>{const b=document.getElementById(id);if(!b)return;const on=sim&&sim.blink===(id==="bl"?"L":"R");b.classList.toggle("on",on);b.setAttribute("aria-pressed",on)})}
function flag(id){if(!sim.errs.has(id)){sim.errs.add(id);sim.flash=1;sim.flashCol=C.red;sim.msg=SIM_TIPS[id][1].split(". ")[0]+"."}}
function changeLane(to){
  if(!sim||sim.lane===to||sim.phase==="exit")return;
  if(sim.phase==="ring"&&sim.blend>=1){
    const need=to==="in"?"L":"R";
    if(sim.blink!==need)flag("laneSig");
  }
  if(to==="in"&&sim.k===1)flag("laneFirst");
  sim.lane=to;
}
const norm=a=>{a=((a%360)+540)%360-180;return a};
function stepSim(dt){
  const s=sim;s.t+=dt;s.flash=Math.max(0,s.flash-dt*1.2);
  const target=s.brake?0:s.gas?180:(s.phase==="approach"?70:100);
  const rate=s.brake?220:120;
  s.v+=Math.max(-rate*dt,Math.min(rate*dt,target-s.v));
  const kmh=Math.round(s.v/4);const el=document.getElementById("kmh");if(el)el.textContent=kmh+" km/h";
  // AI cars circulate counterclockwise and slow behind you
  s.ai.forEach(a=>{let w=95/a.lane*(180/Math.PI);
    if(s.phase==="ring"){const gap=norm(s.th-a.th);if(Math.abs(a.lane-s.r)<15&&gap>0&&gap<28)w=Math.min(w,s.v/s.r*(180/Math.PI))}
    a.th=norm(a.th+w*dt)});
  if(s.phase==="approach"){
    s.y-=s.v*dt;
    if(s.y<CY+R_OUT+42&&s.y>CY+R_OUT+18&&s.v>5)s.msg="Cede a quem circula: olha para a esquerda";
    if(s.y<=CY+R_OUT+20){
      const conflict=simConflict(s);
      if(conflict)flag("yield");else if(!s.errs.has("yield")){s.flash=1;s.flashCol=C.ok;s.msg="Boa entrada. "+(s.k===1?"Mantém-te na via exterior.":"Podes usar a via interior.")}
      s.phase="ring";s.th=-78;s.blend=0;s.bx=s.x;s.by=s.y;if(s.k>1&&s.blink==="R")flag("early");
    }
  }else if(s.phase==="ring"){
    const tr=s.lane==="in"?R_IN:R_OUT;s.r+=Math.max(-45*dt,Math.min(45*dt,tr-s.r));
    if(Math.abs(tr-s.r)<.5&&s.lane==="in"&&s.blink==="L")s.blink=null,updBlink();
    s.th+=s.v/s.r*(180/Math.PI)*dt;s.blend=Math.min(1,s.blend+dt*2.2);
    if(s.v>121)flag("speed");
    const prev=s.exitAng-90;
    if(s.k>1&&!s.passedPrev&&s.th>=prev+8){s.passedPrev=true;if(!s.errs.has("missed"))s.msg="Passaste a saída anterior: pisca à direita e via exterior"}
    if(s.th>=s.exitAng-10){
      if(s.r>R_OUT-6){
        if(s.blink!=="R")flag("exitSig");
        s.phase="exit";s.ex=s.x;s.ey=s.y;s.blend=0;s.msg="A sair…";
      }else{
        flag("missed");s.th-=360;s.passedPrev=false;s.laps++;
        if(s.laps>1){const q=simPos();s.ex=q.x;s.ey=q.y;s.phase="exit";s.blend=0;}
      }
    }
  }else if(s.phase==="exit"){
    s.blend=Math.min(1,s.blend+dt*2);
    s.dist=(s.dist||0)+s.v*dt;
    if(s.dist>230)return endSim();
  }
}
function simPos(){
  const s=sim;
  if(s.phase==="approach"||s.phase==="idle")return{x:s.x,y:s.y,a:0};
  if(s.phase==="ring"){
    const t=s.th*D2R,x=CX+s.r*Math.cos(t),y=CY-s.r*Math.sin(t),a=Math.atan2(-Math.sin(t),Math.cos(t));
    const dx=-Math.sin(t),dy=-Math.cos(t),ang=Math.atan2(dx,-dy);
    if(s.blend<1){const b=s.blend;return{x:s.bx+(x-s.bx)*b,y:s.by+(y-s.by)*b,a:ang*b}}
    return{x,y,a:ang};
  }
  const f=s.exitAng*D2R,ux=Math.cos(f),uy=-Math.sin(f),rx=Math.sin(f),ry=Math.cos(f);
  const px=CX+ux*(R_OUT+10+(s.dist||0))+rx*15,py=CY+uy*(R_OUT+10+(s.dist||0))+ry*15;
  const ang=Math.atan2(ux,-uy);
  if(s.blend<1){const b=s.blend;return{x:s.ex+(px-s.ex)*b,y:s.ey+(py-s.ey)*b,a:ang}}
  return{x:px,y:py,a:ang};
}
function drawSim(){
  const cv=document.getElementById("sc");if(!cv||!sim)return;const c=cv.getContext("2d");
  c.fillStyle=C.grass;c.fillRect(0,0,SW,SH);
  c.fillStyle=C.road;c.fillRect(CX-30,0,60,SH);c.fillRect(0,CY-30,SW,60);
  c.beginPath();c.arc(CX,CY,R_OUT+16,0,7);c.fill();
  // arm markings, drawn for the south arm then rotated
  for(let k=0;k<4;k++){c.save();c.translate(CX,CY);c.rotate(k*Math.PI/2);
    c.strokeStyle=C.paint;c.lineWidth=2;c.setLineDash([8,7]);c.beginPath();c.moveTo(0,R_OUT+18);c.lineTo(0,SH);c.stroke();
    c.setLineDash([5,4]);c.lineWidth=3;c.beginPath();c.moveTo(1,R_OUT+20);c.lineTo(29,R_OUT+20);c.stroke();
    c.setLineDash([]);c.fillStyle=C.paint;for(let i=0;i<3;i++){const x=5+i*9;c.beginPath();c.moveTo(x,R_OUT+27);c.lineTo(x+7,R_OUT+27);c.lineTo(x+3.5,R_OUT+35);c.fill()}
    c.restore()}
  c.setLineDash([7,6]);c.strokeStyle=C.paint;c.lineWidth=1.6;c.beginPath();c.arc(CX,CY,(R_OUT+R_IN)/2,0,7);c.stroke();c.setLineDash([]);
  c.fillStyle="#33603a";c.beginPath();c.arc(CX,CY,R_IN-16,0,7);c.fill();c.strokeStyle=C.paint;c.lineWidth=3;c.stroke();
  // exit numbers
  [1,2,3].forEach(k=>{const f=(-90+90*k)*D2R,x=CX+Math.cos(f)*(R_OUT+48)+Math.sin(f)*15,y=CY-Math.sin(f)*(R_OUT+48)+Math.cos(f)*15;
    const tgt=sim.k===k&&sim.phase!=="idle";c.fillStyle=tgt?C.amber:"rgba(20,22,26,.75)";c.beginPath();c.arc(x,y,12,0,7);c.fill();
    c.fillStyle=tgt?"#1b1b1b":C.paint;c.font="800 15px Barlow Condensed, Arial";c.textAlign="center";c.textBaseline="middle";c.fillText(k+".ª",x,y+1)});
  // AI cars
  sim.ai.forEach(a=>{const t=a.th*D2R,x=CX+a.lane*Math.cos(t),y=CY-a.lane*Math.sin(t);drawCar(c,x,y,a.col,Math.atan2(-Math.sin(t),Math.cos(t)))});
  // you
  const p=simPos();
  c.save();c.translate(p.x,p.y);c.rotate(p.a);c.fillStyle=C.you;rr(c,-13,-22,26,44,6);
  c.fillStyle="rgba(10,12,15,.6)";rr(c,-10,-14,20,9,2);c.fillStyle="rgba(10,12,15,.45)";rr(c,-10,10,20,6,2);
  if(sim.blink&&Math.floor(sim.t*3)%2===0){const sx=sim.blink==="L"?-11:11;c.fillStyle=C.amber;c.beginPath();c.arc(sx,-19,4.5,0,7);c.arc(sx,19,4.5,0,7);c.fill()}
  if(sim.brake&&sim.v>1){c.fillStyle=C.red;c.fillRect(-11,19,6,3);c.fillRect(5,19,6,3)}
  c.restore();
  // message banner
  if(sim.msg){c.font="700 15px Atkinson Hyperlegible, system-ui";c.textAlign="center";c.textBaseline="middle";const w=Math.min(SW-20,c.measureText(sim.msg).width+24);
    c.fillStyle="rgba(20,22,26,.85)";rr(c,(SW-w)/2,10,w,32,8);c.fillStyle=C.paint;c.fillText(sim.msg,SW/2,27,SW-36)}
  if(sim.flash>0){c.globalAlpha=sim.flash;c.strokeStyle=sim.flashCol;c.lineWidth=8;c.strokeRect(4,4,SW-8,SH-8);c.globalAlpha=1}
}
function endSim(){
  const s=sim;s.phase="done";cancelAnimationFrame(s.raf);
  const checks=["yield",s.k===1?"laneFirst":null,s.k>1?"missed":null,"laneSig","exitSig",s.k>1?"early":null,"speed"].filter(Boolean);
  const r={saida:s.k,total:checks.length,certas:checks.filter(id=>!s.errs.has(id)).length,
    decisoes:checks.map(id=>({ok:!s.errs.has(id),nome:SIM_TIPS[id][0],porque:SIM_TIPS[id][1]}))};
  sim=null;aoAcabar(r);
}

function simConflict(s){return s.ai.some(a=>{const d=norm(-78-a.th);return a.lane===R_OUT?(d>-12&&d<70):(d>-5&&d<30)})}

/* ---------- teclado ---------- */
const TECLAS={ArrowLeft:["bl"],ArrowRight:["br"],a:["li"],A:["li"],d:["lo"],D:["lo"],ArrowUp:["gs","gas"],ArrowDown:["bk","brake"]};
function tecla(e,emBaixo){
  const t=TECLAS[e.key];if(!t||!sim||sim.phase==="idle"||e.ctrlKey||e.metaKey||e.altKey)return;
  e.preventDefault();
  const b=document.getElementById(t[0]);if(!b)return;
  if(t[1]){sim[t[1]]=emBaixo;b.classList.toggle("on",emBaixo)}
  else if(emBaixo&&!e.repeat)b.click();
}
addEventListener("keydown",e=>tecla(e,true));addEventListener("keyup",e=>tecla(e,false));

window.CartaXVolante={
  montar(el,fim){stopSim();raiz=el;aoAcabar=fim||(()=>{});intro()},
  comecar(k){startSim(k)},
  parar:stopSim,
  estado:()=>sim,          // para testes
  passo:dt=>{if(sim){stepSim(dt);if(sim)drawSim()}}
};
})();
