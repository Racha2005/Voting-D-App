const {Web3} = require('web3');
const w = new Web3('http://127.0.0.1:7545');
const v = require('./build/contracts/Voting.json');
const addr = v.networks[Object.keys(v.networks)[0]].address;
const c = new w.eth.Contract(v.abi, addr);

async function check() {
  const n = Number(await c.methods.candidateCount().call());
  let total = 0;
  const positions = {
    "School Captain": [], "Sports Captain": [], "Vice Captain": []
  };

  for (let i = 1; i <= n; i++) {
    const x = await c.methods.getCandidate(i).call();
    const votes = Number(x[3]);
    total += votes;
    if (positions[x[2]] !== undefined) positions[x[2]].push({ name: x[1], votes });
  }

  console.log("\n╔══════════════════════════════╗");
  console.log("║        VOTE RESULTS          ║");
  console.log("╚══════════════════════════════╝");

  for (const [pos, cands] of Object.entries(positions)) {
    console.log(`\n▶ ${pos}`);
    cands.forEach(cd => {
      const bar = '█'.repeat(cd.votes) || '░';
      console.log(`  ${cd.name.padEnd(14)} ${bar} ${cd.votes} votes`);
    });
  }

  const accounts = await w.eth.getAccounts();
  let voters = 0;
  const voterList = [];
  for (const acc of accounts) {
    const p1 = await c.methods.hasVotedForPosition(acc, 1).call();
    const p2 = await c.methods.hasVotedForPosition(acc, 2).call();
    const p3 = await c.methods.hasVotedForPosition(acc, 3).call();
    if (p1 || p2 || p3) {
      voters++;
      voterList.push({ acc: acc.slice(0,6)+'...'+acc.slice(-4), p1, p2, p3 });
    }
  }

  console.log("\n▶ Voter Summary");
  if (voterList.length === 0) {
    console.log("  No votes recorded yet!");
  } else {
    voterList.forEach((v, i) => {
      console.log(`  Voter ${i+1}: ${v.acc} | SC:${v.p1?'✅':'❌'} SP:${v.p2?'✅':'❌'} VC:${v.p3?'✅':'❌'}`);
    });
  }

  console.log("\n══════════════════════════════");
  console.log(`  Total votes cast  : ${total}`);
  console.log(`  Total voters      : ${voters}`);
  console.log("══════════════════════════════\n");
}

check();