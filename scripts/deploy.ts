import { ethers } from "hardhat";

async function main() {
  console.log("Deploying AstroDEX contracts to Zama network...");

  // Deploy tokens
  const Token = await ethers.getContractFactory("EncryptedToken");
  
  console.log("Deploying WETH...");
  const weth = await Token.deploy("Wrapped Ether", "WETH", ethers.parseEther("1000000"));
  await weth.waitForDeployment();
  console.log(`WETH deployed to: ${await weth.getAddress()}`);

  console.log("Deploying USDC...");
  const usdc = await Token.deploy("USD Coin", "USDC", ethers.parseEther("1000000"));
  await usdc.waitForDeployment();
  console.log(`USDC deployed to: ${await usdc.getAddress()}`);

  console.log("Deploying DAI...");
  const dai = await Token.deploy("Dai Stablecoin", "DAI", ethers.parseEther("1000000"));
  await dai.waitForDeployment();
  console.log(`DAI deployed to: ${await dai.getAddress()}`);

  // Deploy DEX
  console.log("Deploying EncryptedDEX...");
  const DEX = await ethers.getContractFactory("EncryptedDEX");
  const dex = await DEX.deploy();
  await dex.waitForDeployment();
  console.log(`DEX deployed to: ${await dex.getAddress()}`);

  // Create initial pools
  console.log("\nCreating liquidity pools...");
  await dex.createPool(await weth.getAddress(), await usdc.getAddress());
  console.log("WETH/USDC pool created");
  
  await dex.createPool(await weth.getAddress(), await dai.getAddress());
  console.log("WETH/DAI pool created");

  console.log("\n✅ Deployment complete!");
  console.log("\nContract Addresses:");
  console.log("==================");
  console.log(`WETH: ${await weth.getAddress()}`);
  console.log(`USDC: ${await usdc.getAddress()}`);
  console.log(`DAI: ${await dai.getAddress()}`);
  console.log(`DEX: ${await dex.getAddress()}`);
  
  console.log("\n📝 Update your .env file with these addresses!");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });