// 每行 [T(RAW)相对首点ps, F(FILT)相对同一首点ps, DAC中心码D, PWM计数P]。
// 在第 k 拍先预测、评分，再读 z[k] 更新。只用前一行的控制记录。
// 记录未提供独立回执，故执行器补偿仅是时序假设。这里 T=1 s。
const mean=v=>v.reduce((s,x)=>s+x,0)/v.length;
function metrics(err){
 const a=err.slice(100),m=mean(a),b=a.map(v=>v-m);
 return {rmse:Math.sqrt(mean(a.map(v=>v*v))),bias:m,mae:mean(a.map(Math.abs)),rho:b.slice(1).reduce((s,v,i)=>s+v*b[i],0)/b.reduce((s,v)=>s+v*v,0)}
}
function kf(rows,dim,sigma,q,control,adapt,qd=0.01){
 const n=dim, M=f=>Array.from({length:n},(_,i)=>Array.from({length:n},(_,j)=>f(i,j)));
 const mult=(a,b)=>M((i,j)=>a[i].reduce((s,v,k)=>s+v*b[k][j],0));
 const tr=a=>M((i,j)=>a[j][i]);
 const A=M((i,j)=>[[1,1,0.5],[0,1,1],[0,0,1]][i][j]);
 // 频率随机游走积分协方差。三态时再加入独立频漂随机游走。
 const Q=M((i,j)=>q*q*[[1/3,1/2,0],[1/2,1,0],[0,0,0]][i][j]+(n===3?qd*qd*[[1/20,1/8,1/6],[1/8,1/3,1/2],[1/6,1/2,1]][i][j]:0));
 let R0=sigma*sigma,R=R0,x=[rows[0][0],0,0].slice(0,n),P=M((i,j)=>i===j?[R0,100,0.01][i]:0);
 const cmd=row=>row[2]+(row[3]-50000000)/2500000;
 let c=cmd(rows[0]),err=[0],est=[x[0]],pre=[x[0]],nis=[0],gains=[0],rs=[R],buf=[];
 for(let k=1;k<rows.length;k++){
  let dc=(cmd(rows[k-1])-c)/4;c+=dc;
  let dv=control?-16*dc:0;
  let xp=A.map((row,i)=>row.reduce((s,a,j)=>s+a*x[j],0)+[dv/2,dv,0][i]);
  let F=mult(mult(A,P),tr(A)),pp=M((i,j)=>F[i][j]+Q[i][j]);
  let r=rows[k][0]-xp[0],S=pp[0][0]+R,K=pp.map(row=>row[0]/S);
  x=xp.map((v,i)=>v+K[i]*r);
  // Joseph 协方差更新
  let J=M((i,j)=>(i===j?1:0)-(j===0?K[i]:0)),C=mult(mult(J,pp),tr(J));
  P=M((i,j)=>C[i][j]+K[i]*R*K[j]);
  err.push(r);pre.push(xp[0]);est.push(x[0]);nis.push(r*r/S);gains.push(K[0]);rs.push(R);
  // 第 k 拍的统计只影响 k+1 及后续。64点窗口及限幅用于学习。
  if(adapt){
   buf.push([r,pp[0][0]]);if(buf.length>64)buf.shift();
   if(buf.length===64){
    let mu=mean(buf.map(p=>p[0]));
    let candidate=buf.reduce((s,p)=>s+(p[0]-mu)**2,0)/63-mean(buf.map(p=>p[1]));
    R=0.95*R+0.05*Math.max(0.25*R0,Math.min(4*R0,candidate));
   }
  }
 }
 return {...metrics(err),pre,err,est,nis:mean(nis.slice(100)),gain:mean(gains.slice(100)),rs};
}
function hold(rows){return metrics(rows.map((v,k)=>k?v[0]-rows[k-1][1]:0))}
