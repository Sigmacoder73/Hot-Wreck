// Replays the browser game's winning runs and saves the exact results for the Godot test to compare with.
require('../../hot-wreck/sim.js');const fs=require('fs'),{DEFS,build,reset,step}=globalThis.HW;
const out=fs.readFileSync(__dirname+'/runs.txt','utf8').trim().split('\n').map(l=>{const n=+l.slice(0,2)-1,path=l.split('|').pop().trim(),L=build(DEFS[n]),S=reset(L);let k=0;const mid=[];
 for(const c of path)for(let i=0;i<60&&!S.win&&!S.dead;i++){step(L,S,c==='G'?1:c==='B'?-1:0);if(++k%240===0)mid.push([S.x,S.y,S.a])}
 return{level:n,path,steps:k,win:S.win,mid}});
fs.writeFileSync(__dirname+'/winning_runs.json',JSON.stringify(out));fs.unlinkSync(__dirname+'/runs.txt');console.log(out.filter(r=>r.win).length+' winning runs saved');
