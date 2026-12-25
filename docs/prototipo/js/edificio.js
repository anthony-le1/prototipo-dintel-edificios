/* Edificio en 3D: un volumen por departamento, con luz según su estado. Se dibuja solo mientras algo cambia. */
(function(){var E=$('#esc'),G=$('#gl');function sin(){var i=new Image();i.src='img/edificio.webp';i.alt='';E.appendChild(i)}
if(!window.THREE){sin();return}var T=THREE,R;try{R=new T.WebGLRenderer({antialias:true,alpha:true})}catch(e){sin();return}
var quieto=matchMedia('(prefers-reduced-motion:reduce)').matches;R.outputEncoding=T.sRGBEncoding;R.toneMapping=T.ACESFilmicToneMapping;R.toneMappingExposure=1.05;R.shadowMap.enabled=true;R.shadowMap.type=T.PCFSoftShadowMap;E.insertBefore(R.domElement,G);
var s=new T.Scene(),c=new T.PerspectiveCamera(24,1,.1,120),g=new T.Group();s.add(g);
s.add(new T.HemisphereLight(0x9fb6c8,0x1a2229,.34));var L=new T.DirectionalLight(0xcfe0ec,.62);L.position.set(7,12,9);L.castShadow=true;L.shadow.mapSize.set(2048,2048);L.shadow.bias=-.0008;L.shadow.normalBias=.03;var q=L.shadow.camera;q.left=-8;q.right=8;q.top=11;q.bottom=-3;s.add(L);
function mat(h,r,m){return new T.MeshStandardMaterial({color:h,roughness:r===undefined?.8:r,metalness:m||0})}
function caja(w,h,d,m,x,y,z,p){var b=new T.Mesh(new T.BoxGeometry(w,h,d),m);b.position.set(x,y,z);b.castShadow=b.receiveShadow=true;(p||g).add(b);return b}
var lo=mat(0xe9edef,.85),mu=mat(0xcfd6db,.9),os=mat(0x27323b,.6),vi=new T.MeshStandardMaterial({color:0xbfd4de,roughness:.08,metalness:.1,transparent:true,opacity:.22,depthWrite:false}),me=mat(0x36424c,.45,.5);
var su=new T.Mesh(new T.CircleGeometry(30,64),new T.ShadowMaterial({opacity:.45}));su.rotation.x=-Math.PI/2;su.receiveShadow=true;g.add(su);
var W=1.7,HP=1.02,D=2.5,PB=1.15,pisos=[],UN={},hit=[];
/* planta baja */
var pb=new T.Group();g.add(pb);caja(4*W+.1,PB-.1,D-.5,os,0,PB/2,-.1,pb);for(var i=0;i<5;i++)caja(.14,PB,.14,lo,-2*W+i*W,PB/2,D/2-.05,pb);var ent=caja(1.25,.82,.04,new T.MeshStandardMaterial({color:0x111111,emissive:0xffd9a0,emissiveIntensity:.85}),0,.45,D/2-.33,pb);caja(4*W+3.4,.1,D+4,mat(0x3a4650,.95),0,-.02,.5,pb);
for(var p=1;p<7;p++){var f=new T.Group();f.userData.y=PB+(p-1)*HP;pisos.push(f);g.add(f);caja(4*W+.34,.11,D+.72,lo,0,.055,.14,f);caja(.1,HP-.1,D,mu,-2*W-.02,HP/2+.05,0,f);caja(.1,HP-.1,D,mu,2*W+.02,HP/2+.05,0,f);caja(4*W,HP-.1,.08,mu,0,HP/2+.05,-D/2+.04,f);
 for(var k=1;k<5;k++){var id=p*100+k,X=-2*W+(k-.5)*W,m=new T.MeshStandardMaterial({color:0x222a31,roughness:.7,emissive:0x000000,emissiveIntensity:1});var u=new T.Group();u.position.set(X,0,0);f.add(u);
  if(k>1)caja(.08,HP-.1,D+.3,mu,-W/2,HP/2+.05,.1,u);
  var in0=caja(W-.12,HP-.16,.05,m,0,HP/2+.05,D/2-.32,u);in0.userData.id=id;hit.push(in0);
  [-.27,.27].forEach(function(o){caja(.035,HP-.16,.05,me,o,HP/2+.05,D/2-.27,u)});caja(W-.12,.035,.05,me,0,HP*.8,D/2-.27,u);
  var cr=caja(W-.14,.36,.025,vi,0,.29,D/2+.42,u);cr.castShadow=false;cr.userData.id=id;hit.push(cr);var tr=new T.MeshStandardMaterial({color:0x36424c,roughness:.5,emissive:0x000000});caja(W-.1,.035,.05,tr,0,.485,D/2+.42,u);
  UN[id]={m:m,t:tr,e:new T.Color(0),x:0,meta:new T.Color(0),mt:new T.Color(0)}}}
var te=new T.Group();te.userData.y=PB+6*HP;pisos.push(te);g.add(te);caja(4*W+.44,.14,D+.8,lo,0,.07,.14,te);caja(4*W+.3,.28,.08,lo,0,.26,D/2+.45,te);caja(1.5,.62,1.1,mu,-1.5,.4,-.4,te);
/* árboles */
[[-4.35,1.5,.9],[-3.9,2.5,.65],[4.3,1.9,.8],[4.5,.1,1]].forEach(function(a){var t=new T.Mesh(new T.CylinderGeometry(.05,.07,1,10),mat(0x4a3f35));t.position.set(a[0],.5,a[1]);t.castShadow=true;g.add(t);[[0,1.35,.62],[.28,1.1,.42],[-.26,1.15,.44]].forEach(function(b){var h=new T.Mesh(new T.IcosahedronGeometry(b[2]*a[2],2),mat(0x2f4a45,1));h.position.set(a[0]+b[0],b[1],a[1]+b[0]*.6);h.castShadow=true;g.add(h)})});
var aro=new T.LineSegments(new T.EdgesGeometry(new T.BoxGeometry(W-.02,HP-.04,.9)),new T.LineBasicMaterial({color:0xffffff}));g.add(aro);
var CO={ok:[0xd9882e,.95],pen:[0x3d5262,.55],mora:[0xa3211a,.85],rev:[0x1f8fb3,.9]},t0=0,raf=0,rot=-.42,ob=-.42,fin=0,ult=0;
function pinta(){Object.keys(UN).forEach(function(id){var e=CO[est(+id)],u=UN[id];u.meta.set(e[0]).convertSRGBToLinear().multiplyScalar(e[1])});var p=Math.floor(S.sel/100),k=S.sel%100;aro.position.set(-2*W+(k-.5)*W,PB+(p-1)*HP+HP/2+.06,D/2-.05);fin=performance.now()+1300;arranca()}
function suave(x){x=Math.max(0,Math.min(1,x));return 1-Math.pow(1-x,4)}
function cuadro(n){raf=0;if(!t0)t0=n;var t=(n-t0)/1000,ent=t<3.1&&!quieto;pisos.forEach(function(f,i){var a=quieto?1:suave((t-.15-i*.2)/1);f.position.y=f.userData.y+(1-a)*(3.4+i*.3);f.visible=a>0.001;f.scale.setScalar(.92+.08*a)});
 Object.keys(UN).forEach(function(id,i){var u=UN[id];if(quieto||t>1.5+i*.045)u.e.lerp(u.meta,quieto?1:.12);u.m.emissive.copy(u.e);u.t.emissive.copy(u.e).multiplyScalar(.55)});aro.visible=!ent;
 rot+=(ob-rot)*.08;g.rotation.y=rot;R.render(s,c);if(ent||n<fin||Math.abs(ob-rot)>.002)arranca()}
function arranca(){if(!raf&&E.offsetParent)raf=requestAnimationFrame(cuadro)}
function mide(){var w=E.clientWidth,h=E.clientHeight;if(!w)return;R.setPixelRatio(Math.min(devicePixelRatio||1,1.75));R.setSize(w,h,false);c.aspect=w/h;var z=Math.max(23.5,22/c.aspect);c.position.set(0,6.4,z);c.lookAt(0,3.95,0);c.updateProjectionMatrix();fin=performance.now()+200;arranca()}
var ra=new T.Raycaster(),v=new T.Vector2();function cual(e){var b=E.getBoundingClientRect();v.set((e.clientX-b.left)/b.width*2-1,1-(e.clientY-b.top)/b.height*2);ra.setFromCamera(v,c);var h=ra.intersectObjects(hit)[0];return h&&h.object.userData.id}
E.addEventListener('pointermove',function(e){if(e.pointerType==='touch')return;var b=E.getBoundingClientRect(),x=(e.clientX-b.left)/b.width;if(!quieto)ob=-.42+(x-.5)*.5;arranca();var id=cual(e);G.style.opacity=id?1:0;if(id){G.innerHTML='<b>'+id+'</b>'+NE[est(id)][0]+(tot(id)?', '+usd(tot(id)):'');G.style.transform='translate('+Math.min(e.clientX-b.left+16,b.width-G.offsetWidth-8)+'px,'+Math.max(8,e.clientY-b.top-60)+'px)'}});
E.addEventListener('pointerleave',function(){G.style.opacity=0;ob=-.42;arranca()});E.addEventListener('click',function(e){var id=cual(e);if(id){elige(id);decir('Departamento '+id+': '+NE[est(id)][0])}});
var ro=new ResizeObserver(mide);ro.observe(E);window.edif={pinta:pinta,mide:mide,listo:function(){return !raf&&t0}};pinta();mide()})();
