const express = require("express");
const path = require("path");
const app = express();

app.use(express.static(path.join(__dirname, "public")));

app.get("/contract-address", (req, res) => {
  delete require.cache[require.resolve("./build/contracts/Voting.json")];
  const voting = require("./build/contracts/Voting.json");
  const networkId = Object.keys(voting.networks)[0];
  const address = voting.networks[networkId].address;
  res.json({ address, abi: voting.abi });
});

app.get("/", (req, res) => {
  res.sendFile(path.join(__dirname, "public", "index.html"));
});

app.listen(3000, () => {
  console.log("Voting app running at http://localhost:3000");
});