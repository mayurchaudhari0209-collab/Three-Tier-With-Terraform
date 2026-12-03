
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Three-Tier Architecture using Terraform</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Unbounded:wght@600;800&family=Manrope:wght@400;500;700&family=JetBrains+Mono:wght@400;700&display=swap" rel="stylesheet">
<style>
:root{--ink:#0c0a26;--ink2:#171340;--line:#332d6b;--tf:#7b42bc;--lilac:#c9a8ff;--coral:#ff6b81;--amber:#ffb020;--aqua:#4de8d8;--text:#ece9ff;--mut:#a9a6d0}
*{box-sizing:border-box}
body{margin:0;background:var(--ink);color:var(--text);font:400 1rem/1.65 Manrope,"Segoe UI",Arial,sans-serif;overflow-x:hidden}
body::before{content:"";position:fixed;inset:-20%;z-index:-2;background:radial-gradient(40% 40% at 18% 18%,rgba(123,66,188,.6),transparent),radial-gradient(35% 35% at 82% 28%,rgba(255,107,129,.22),transparent),radial-gradient(40% 40% at 60% 92%,rgba(77,232,216,.15),transparent);animation:drift 22s ease-in-out infinite alternate}
body::after{content:"";position:fixed;inset:0;z-index:-1;background:linear-gradient(rgba(255,255,255,.035) 1px,transparent 1px) 0 0/48px 48px,linear-gradient(90deg,rgba(255,255,255,.035) 1px,transparent 1px) 0 0/48px 48px;-webkit-mask:radial-gradient(ellipse at 50% 20%,#000,transparent 75%);mask:radial-gradient(ellipse at 50% 20%,#000,transparent 75%)}
@keyframes drift{to{transform:translate3d(5%,3%,0) rotate(7deg)}}
.wrap{max-width:1120px;margin:0 auto;padding:0 22px}
h1,h2,h3{font-family:Unbounded,"Segoe UI",Arial,sans-serif;margin:0;line-height:1.1}
a:focus-visible{outline:3px solid var(--aqua);outline-offset:3px}

.hero{padding:44px 0 30px}
.who{display:inline-flex;align-items:center;gap:12px;padding:6px 18px 6px 6px;border:1px solid var(--line);border-radius:99px;background:rgba(23,19,64,.7);font-weight:700}
.who i{width:38px;height:38px;border-radius:50%;background:linear-gradient(135deg,var(--tf),var(--coral));display:grid;place-items:center;font:800 1rem Unbounded,sans-serif;font-style:normal}
.who span{display:block;font-weight:400;color:var(--mut);font-size:.82rem;line-height:1.2}
h1{font-size:clamp(2rem,5.6vw,4.4rem);font-weight:800;letter-spacing:-.03em;margin:34px 0 18px;max-width:15ch}
h1 span{display:inline-block;background:linear-gradient(100deg,#fff 20%,var(--lilac) 40%,var(--aqua) 50%,var(--coral) 60%,#fff 80%) 0 0/250% 100%;-webkit-background-clip:text;background-clip:text;color:transparent;animation:rise 1s cubic-bezier(.2,.8,.2,1) both,shine 7s linear infinite;animation-delay:calc(var(--i)*.13s)}
@keyframes shine{to{background-position:-250% 0}}
@keyframes rise{from{opacity:0;transform:translateY(46px) skewY(4deg)}}
.lede{max-width:52ch;color:var(--mut);font-size:1.1rem;margin:0 0 26px}
.now{display:flex;flex-wrap:wrap;gap:14px 24px;align-items:center;justify-content:space-between;padding:16px 20px;border:1px solid var(--line);border-radius:16px;background:rgba(23,19,64,.75);backdrop-filter:blur(8px)}
.now p{margin:0}.now b{font:700 .92rem "JetBrains Mono",ui-monospace,monospace;color:var(--aqua)}
.dot{display:inline-block;width:9px;height:9px;border-radius:50%;background:var(--aqua);margin-right:9px;animation:pulse 1.6s infinite}
@keyframes pulse{0%{box-shadow:0 0 0 0 rgba(77,232,216,.7)}100%{box-shadow:0 0 0 12px rgba(77,232,216,0)}}
.btn{background:linear-gradient(135deg,var(--amber),#ff7a45);color:#1b1230;font-weight:800;padding:12px 22px;border-radius:12px;text-decoration:none;transition:transform .15s}
.btn:hover{transform:translateY(-2px)}

main section{padding:46px 0 8px}
h2{font-size:clamp(1.5rem,3.2vw,2.3rem);font-weight:600;letter-spacing:-.02em;margin-bottom:10px}
.sub{color:var(--mut);max-width:58ch;margin:0 0 24px}
.glass{border:1px solid var(--line);border-radius:22px;background:rgba(23,19,64,.72);backdrop-filter:blur(8px)}
.scroll{overflow-x:auto;padding:14px}
.scroll svg{display:block;width:100%;min-width:760px;height:auto}
.node{fill:#1d1950;stroke-width:2}.web{stroke:var(--aqua)}.app{stroke:var(--lilac)}.db{stroke:var(--amber)}.usr{stroke:var(--coral)}
.az{fill:rgba(255,255,255,.03);stroke:var(--line);stroke-dasharray:5 6}
.lbl{fill:var(--text);font:700 14px Manrope,sans-serif;text-anchor:middle}
.sm{fill:var(--mut);font:12px Manrope,sans-serif;text-anchor:middle}
.flow{fill:none;stroke:#5b52b0;stroke-width:2;stroke-dasharray:6 8;animation:dash 1.1s linear infinite}
@keyframes dash{to{stroke-dashoffset:-14}}
.pk{filter:drop-shadow(0 0 6px var(--amber))}
.ring{fill:none;stroke:var(--amber);stroke-width:2;transform-box:fill-box;transform-origin:center;animation:ring 2.4s ease-out infinite}
@keyframes ring{from{opacity:.8;transform:scale(1)}to{opacity:0;transform:scale(1.5)}}
.tiers{display:grid;grid-template-columns:repeat(auto-fit,minmax(230px,1fr));gap:26px;margin-top:22px}
.tiers div{padding-top:12px;border-top:3px solid var(--aqua)}
.tiers div:nth-child(2){border-color:var(--lilac)}.tiers div:nth-child(3){border-color:var(--amber)}
.tiers h3{font-size:1rem;margin-bottom:6px}.tiers p{margin:0;color:var(--mut);font-size:.95rem}

.vs{display:grid;grid-template-columns:repeat(auto-fit,minmax(310px,1fr));gap:22px}
.panel{padding:24px}
.panel h3{font-size:1.15rem}.panel p{margin:6px 0 0;color:var(--mut);font-size:.95rem}
.tag{display:inline-block;margin-top:6px;font:700 .85rem "JetBrains Mono",ui-monospace,monospace;color:var(--aqua)}
.blocks{display:grid;grid-template-columns:repeat(3,1fr);gap:12px;margin:20px 0 8px}
.blocks i{height:68px;border-radius:12px;border:1.5px solid var(--lilac);background:#1d1950 linear-gradient(var(--line),var(--line)) 12px 20px/45% 5px no-repeat;position:relative;animation:build 9s ease-in-out infinite;animation-delay:calc(var(--i)*.35s)}
.blocks i::before{content:"";position:absolute;right:12px;top:18px;width:9px;height:9px;border-radius:50%;background:var(--lilac)}
.cfg i{animation-name:build,conf}
.cfg i::after{content:"\2713";position:absolute;inset:0;display:grid;place-items:center;padding-top:26px;font-weight:800;color:var(--coral);opacity:0;animation:tick 9s ease-in-out infinite;animation-delay:calc(var(--i)*.35s)}
@keyframes build{0%{transform:scale(.4);opacity:0}8%,86%{transform:scale(1);opacity:1}96%,100%{transform:scale(.4);opacity:0}}
@keyframes conf{0%,24%{background-color:#1d1950;border-color:var(--lilac)}34%,100%{background-color:rgba(255,107,129,.22);border-color:var(--coral)}}
@keyframes tick{0%,30%{opacity:0;transform:scale(.3)}38%,86%{opacity:1;transform:scale(1)}96%,100%{opacity:0}}

.how{display:grid;grid-template-columns:1.25fr .75fr;gap:22px;align-items:start}
.term{overflow:hidden}
.bar{display:flex;align-items:center;gap:7px;padding:12px 16px;border-bottom:1px solid var(--line);color:var(--mut);font:.8rem "JetBrains Mono",monospace}
.bar b{width:11px;height:11px;border-radius:50%;background:var(--coral)}.bar b:nth-child(2){background:var(--amber)}.bar b:nth-child(3){background:var(--aqua)}.bar span{margin-left:8px}
#out{height:350px;overflow:hidden;padding:16px 18px;font:.86rem/1.65 "JetBrains Mono",ui-monospace,Consolas,monospace;white-space:pre-wrap;color:#cfcbf3}
#out .cmd{color:#fff;font-weight:700}.plus{color:var(--aqua)}.ok{color:#8df0b0}
#out .cmd:last-child::after{content:"\258D";color:var(--aqua);animation:blink 1s steps(1) infinite}
@keyframes blink{50%{opacity:0}}
#steps{list-style:none;margin:0;padding:0;counter-reset:s}
#steps li{counter-increment:s;position:relative;padding:11px 0 11px 46px;color:var(--mut);transition:color .3s}
#steps li::before{content:counter(s);position:absolute;left:0;top:8px;width:30px;height:30px;border-radius:50%;border:1.5px solid var(--line);display:grid;place-items:center;font-weight:700;font-size:.85rem;transition:.3s}
#steps li.on{color:#fff}#steps li.on::before{background:var(--tf);border-color:var(--lilac);box-shadow:0 0 18px rgba(123,66,188,.9)}
code{font-family:"JetBrains Mono",ui-monospace,monospace;font-size:.88em;color:var(--lilac)}
#chips{display:flex;flex-wrap:wrap;gap:8px;margin-top:16px}
#chips span{padding:5px 13px;border-radius:99px;border:1px solid var(--line);color:var(--mut);font:700 .8rem "JetBrains Mono",monospace;transition:.4s}
#chips span.on{background:rgba(77,232,216,.15);border-color:var(--aqua);color:var(--aqua);transform:translateY(-3px)}

footer{margin-top:56px;border-top:1px solid var(--line);padding:34px 0 46px;background:rgba(12,10,38,.8)}
footer .wrap{display:flex;flex-wrap:wrap;gap:18px;justify-content:space-between;align-items:center}
footer .links{display:flex;flex-wrap:wrap;gap:10px}
footer a{color:#fff;text-decoration:none;border:1px solid var(--line);padding:9px 16px;border-radius:10px;font-weight:700}
footer a:hover{background:var(--tf);border-color:var(--lilac)}
footer small{width:100%;color:var(--mut);word-break:break-all}
.web{filter:drop-shadow(0 0 10px rgba(77,232,216,.45))}.app{filter:drop-shadow(0 0 10px rgba(201,168,255,.45))}.db{filter:drop-shadow(0 0 12px rgba(255,176,32,.5))}.usr{filter:drop-shadow(0 0 10px rgba(255,107,129,.45))}
.flow{stroke:#8a7ae0}
.glass{position:relative;transition:border-color .3s,box-shadow .3s}
.glass::before{content:"";position:absolute;inset:0;border-radius:inherit;pointer-events:none;background:radial-gradient(380px circle at var(--mx,50%) var(--my,0%),rgba(201,168,255,.2),transparent 60%);opacity:0;transition:opacity .3s;z-index:1}
.glass:hover{border-color:var(--lilac);box-shadow:0 18px 60px rgba(123,66,188,.35)}
.glass:hover::before{opacity:1}
.term{box-shadow:0 24px 80px rgba(123,66,188,.3)}
h2::after{content:"";display:block;width:64px;height:4px;border-radius:4px;margin-top:12px;background:linear-gradient(90deg,var(--tf),var(--coral),var(--amber))}
.stats{display:grid;grid-template-columns:repeat(auto-fit,minmax(150px,1fr));gap:14px;margin-top:18px}
.stats div{padding:16px 18px;border-radius:16px;border:1px solid var(--line);background:rgba(23,19,64,.6)}
.stats b{display:block;font:800 2.3rem/1.1 Unbounded,sans-serif;background:linear-gradient(135deg,var(--aqua),var(--lilac) 60%,var(--coral));-webkit-background-clip:text;background-clip:text;color:transparent}
.stats span{color:var(--mut);font-size:.9rem}
.marq{overflow:hidden;margin:6px 0 0;border-block:1px solid var(--line);background:rgba(23,19,64,.55);-webkit-mask:linear-gradient(90deg,transparent,#000 10%,#000 90%,transparent);mask:linear-gradient(90deg,transparent,#000 10%,#000 90%,transparent)}
#mq{display:flex;width:max-content;padding:16px 0;animation:marq 32s linear infinite}
#mq span{display:flex;align-items:center;gap:44px;padding-right:44px;font:600 1.05rem Unbounded,sans-serif;color:var(--lilac);white-space:nowrap}
#mq span::after{content:"\25C6";font-size:.6em;color:var(--coral)}
@keyframes marq{to{transform:translateX(-50%)}}
@media(max-width:860px){.how{grid-template-columns:1fr}}
@media(prefers-reduced-motion:reduce){*,*::before,*::after{animation:none!important}}
</style>
</head>
<body>
<header class="hero"><div class="wrap">
  <div class="who"><i>M</i><div>Mayur Chaudhari<span>Associate Cloud Engineer, AWS and DevOps</span></div></div>
  <h1><span style="--i:0">Three-Tier</span> <span style="--i:1">Architecture</span> <span style="--i:2">using</span> <span style="--i:3">Terraform</span></h1>
  <p class="lede">A highly available web, app and database stack on AWS, written in HCL and built with one command.</p>
  <div class="now">
    <p><span class="dot"></span>This page is served by instance <b>__INSTANCE_ID__</b> in <b>__AZ__</b>. Refresh to reach another one.</p>
    <a class="btn" href="/app/">Call the App Tier &rarr;</a>
  </div>
  <div class="stats">
    <div><b data-n="3">3</b><span>tiers</span></div>
    <div><b data-n="2">2</b><span>Availability Zones</span></div>
    <div><b data-n="1">1</b><span>command to build it</span></div>
    <div><b data-n="0">0</b><span>console clicks</span></div>
  </div>
</div></header>
<div class="marq" aria-hidden="true"><div id="mq"><span>Terraform</span><span>HCL</span><span>AWS</span><span>VPC</span><span>Load Balancer</span><span>Auto Scaling</span><span>RDS</span><span>Multi-AZ</span><span>Ansible</span></div></div>

<main class="wrap">
<section>
  <h2>Follow one request</h2>
  <p class="sub">Each glowing packet is a visitor. It enters the load balancer, lands on a web instance in one of two Availability Zones, passes through the app tier and reaches the database.</p>
  <div class="glass scroll">
  <svg viewBox="0 0 1000 420" role="img" aria-label="Animated request flow from visitor through load balancer, web tier, app tier to RDS database across two Availability Zones">
    <rect class="az" x="380" y="48" width="350" height="116" rx="16"/><rect class="az" x="380" y="256" width="350" height="116" rx="16"/>
    <text class="sm" x="555" y="64">Availability Zone A</text><text class="sm" x="555" y="274">Availability Zone B</text>
    <text class="sm" x="455" y="26">Web tier</text><text class="sm" x="655" y="26">App tier</text><text class="sm" x="870" y="26">Database tier</text>
    <path id="rA" class="flow" d="M120 210H290C340 210 350 105 400 105H600H710C760 105 770 210 810 210"/>
    <path id="rB" class="flow" d="M120 210H290C340 210 350 315 400 315H600H710C760 315 770 210 810 210"/>
    <rect class="node usr" x="20" y="170" width="100" height="80" rx="14"/><text class="lbl" x="70" y="206">Visitor</text><text class="sm" x="70" y="226">browser</text>
    <rect class="node web" x="190" y="170" width="100" height="80" rx="14"/><text class="lbl" x="240" y="206">Load</text><text class="lbl" x="240" y="224">balancer</text>
    <rect class="ring" x="190" y="170" width="100" height="80" rx="14"/>
    <rect class="node web" x="400" y="70" width="110" height="70" rx="14"/><text class="lbl" x="455" y="101">Web</text><text class="sm" x="455" y="120">instance</text>
    <rect class="node web" x="400" y="280" width="110" height="70" rx="14"/><text class="lbl" x="455" y="311">Web</text><text class="sm" x="455" y="330">instance</text>
    <rect class="node app" x="600" y="70" width="110" height="70" rx="14"/><text class="lbl" x="655" y="101">App</text><text class="sm" x="655" y="120">instance</text>
    <rect class="node app" x="600" y="280" width="110" height="70" rx="14"/><text class="lbl" x="655" y="311">App</text><text class="sm" x="655" y="330">instance</text>
    <rect class="node db" x="810" y="170" width="120" height="80" rx="14"/><text class="lbl" x="870" y="206">RDS</text><text class="sm" x="870" y="226">database</text>
    <rect class="ring" style="animation-delay:1.2s" x="810" y="170" width="120" height="80" rx="14"/>
    <g class="pk" fill="#ffb020">
      <circle r="5"><animateMotion dur="5s" begin="0s" repeatCount="indefinite"><mpath href="#rA"/></animateMotion></circle>
      <circle r="5"><animateMotion dur="5s" begin="1.7s" repeatCount="indefinite"><mpath href="#rA"/></animateMotion></circle>
      <circle r="5"><animateMotion dur="5s" begin="3.4s" repeatCount="indefinite"><mpath href="#rA"/></animateMotion></circle>
      <circle r="5" fill="#4de8d8"><animateMotion dur="5s" begin=".8s" repeatCount="indefinite"><mpath href="#rB"/></animateMotion></circle>
      <circle r="5" fill="#4de8d8"><animateMotion dur="5s" begin="2.5s" repeatCount="indefinite"><mpath href="#rB"/></animateMotion></circle>
      <circle r="5" fill="#4de8d8"><animateMotion dur="5s" begin="4.2s" repeatCount="indefinite"><mpath href="#rB"/></animateMotion></circle>
    </g>
  </svg></div>
  <div class="tiers">
    <div><h3>Web tier</h3><p>Instances in public subnets across two Availability Zones. The load balancer spreads visitors between them.</p></div>
    <div><h3>App tier</h3><p>Runs the application logic and answers calls to <code>/app/</code>.</p></div>
    <div><h3>Database tier</h3><p>RDS in private subnets, reachable only from the app tier.</p></div>
  </div>
</section>

<section>
  <h2>Terraform builds, Ansible configures</h2>
  <p class="sub">Terraform provisions the infrastructure. Ansible configures what runs on it.</p>
  <div class="vs">
    <div class="glass panel"><h3>Terraform</h3><p>Creates servers, networks and databases from code.</p>
      <div class="blocks"><i style="--i:0"></i><i style="--i:1"></i><i style="--i:2"></i><i style="--i:3"></i><i style="--i:4"></i><i style="--i:5"></i></div>
      <span class="tag">terraform apply: 6 resources created</span></div>
    <div class="glass panel"><h3>Ansible</h3><p>Installs and configures software on servers that already exist.</p>
      <div class="blocks cfg"><i style="--i:0"></i><i style="--i:1"></i><i style="--i:2"></i><i style="--i:3"></i><i style="--i:4"></i><i style="--i:5"></i></div>
      <span class="tag">ansible-playbook: 6 hosts configured</span></div>
  </div>
</section>

<section>
  <h2>From HCL to a running stack</h2>
  <p class="sub">HCL (HashiCorp Configuration Language) describes the end state you want. Terraform works out the steps.</p>
  <div class="how">
    <div class="glass term"><div class="bar"><b></b><b></b><b></b><span>terminal</span></div><div id="out" aria-live="off"></div></div>
    <div>
      <ol id="steps">
        <li class="on">Write <code>.tf</code> files in HCL: VPC, subnets, ALB, ASG and RDS.</li>
        <li><code>terraform init</code> downloads the AWS provider.</li>
        <li><code>terraform plan</code> previews what will be created.</li>
        <li><code>terraform apply</code> builds it on AWS.</li>
        <li><code>terraform destroy</code> removes everything.</li>
      </ol>
      <div id="chips"><span>VPC</span><span>Subnets</span><span>ALB</span><span>ASG</span><span>RDS</span></div>
    </div>
  </div>
</section>
</main>

<footer><div class="wrap">
  <div>Created by <b>Mayur Chaudhari</b></div>
  <div class="links">
    <a href="https://github.com/sukhada30github" target="_blank" rel="noopener">GitHub</a>
    <a href="https://github.com/sukhada30github/3-Tier-Application-with-Terraform" target="_blank" rel="noopener">GitHub Repo</a>
    <a href="https://www.linkedin.com/in/sukhada-wagale-0961002b0/" target="_blank" rel="noopener">LinkedIn</a>
  </div>
  <small>Repo: https://github.com/sukhada30github/3-Tier-Application-with-Terraform.git</small>
</div></footer>

<script>
(function(){
  var still=matchMedia('(prefers-reduced-motion: reduce)').matches;
  if(still){document.querySelectorAll('svg').forEach(function(s){try{s.pauseAnimations()}catch(e){}})}
  var out=document.getElementById('out'),
      steps=[].slice.call(document.querySelectorAll('#steps li')),
      chips=[].slice.call(document.querySelectorAll('#chips span'));
  var sleep=function(ms){return new Promise(function(r){setTimeout(r,still?0:ms)})};
  var S=[
    {c:'terraform init',s:1,o:['Initializing provider plugins...','Installing hashicorp/aws','Terraform has been successfully initialized!']},
    {c:'terraform plan',s:2,o:['+ aws_vpc.main','+ aws_subnet.public[0..1]','+ aws_lb.web','+ aws_autoscaling_group.app','+ aws_db_instance.rds','Plan: 14 to add, 0 to change, 0 to destroy.']},
    {c:'terraform apply -auto-approve',s:3,lit:1,o:['aws_vpc.main: Creation complete','aws_subnet.public: Creation complete','aws_lb.web: Creation complete','aws_autoscaling_group.app: Creation complete','aws_db_instance.rds: Creation complete','Apply complete! Resources: 14 added.']},
    {c:'terraform destroy -auto-approve',s:4,reset:1,o:['Destroy complete! Resources: 14 destroyed.']}
  ];
  function mark(i){steps.forEach(function(el,j){el.classList.toggle('on',j===i)})}
  function add(t,cls){var d=document.createElement('div');if(cls)d.className=cls;d.textContent=t;out.appendChild(d);out.scrollTop=out.scrollHeight;return d}
  async function run(){
    for(;;){
      out.textContent='';chips.forEach(function(c){c.classList.remove('on')});mark(0);await sleep(900);
      for(var k of S){
        if(still&&k.reset)break;
        mark(k.s);var d=add('$ ','cmd');
        for(var ch of k.c){d.textContent+=ch;await sleep(45)}
        await sleep(350);
        for(var n=0;n<k.o.length;n++){
          var l=k.o[n];add(l,l.charAt(0)==='+'?'plus':(/complete|Apply/.test(l)?'ok':''));
          if(k.lit&&chips[n])chips[n].classList.add('on');
          await sleep(320);
        }
        if(k.reset)chips.forEach(function(c){c.classList.remove('on')});
        await sleep(900);
      }
      if(still)break;
      await sleep(1800);
    }
  }
  run();
  var mq=document.getElementById('mq');mq.innerHTML+=mq.innerHTML;
  document.querySelectorAll('.glass').forEach(function(el){
    el.addEventListener('pointermove',function(e){var r=el.getBoundingClientRect();el.style.setProperty('--mx',(e.clientX-r.left)+'px');el.style.setProperty('--my',(e.clientY-r.top)+'px')});
  });
  if(!still){document.querySelectorAll('.stats b').forEach(function(b,i){
    var n=+b.dataset.n,t0=null;b.textContent='0';
    function f(t){if(t0===null)t0=t+i*150;var p=Math.min(Math.max((t-t0)/1400,0),1);b.textContent=Math.round(n*(1-Math.pow(1-p,3)));if(p<1)requestAnimationFrame(f)}
    requestAnimationFrame(f);
  })}
})();
</script>
</body>
</html>
