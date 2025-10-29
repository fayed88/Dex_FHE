import { expect } from "chai";
import { ethers } from "hardhat";
import { EncryptedDEX, EncryptedToken } from "../typechain-types";

describe("EncryptedDEX", function () {
  let dex: EncryptedDEX;
  let tokenA: EncryptedToken;
  let tokenB: EncryptedToken;
  let owner: any;
  let user: any;

  beforeEach(async function () {
    [owner, user] = await ethers.getSigners();

    const Token = await ethers.getContractFactory("EncryptedToken");
    tokenA = await Token.deploy("Token A", "TKA", ethers.parseEther("1000000"));
    tokenB = await Token.deploy("Token B", "TKB", ethers.parseEther("1000000"));

    const DEX = await ethers.getContractFactory("EncryptedDEX");
    dex = await DEX.deploy();
  });

  it("Should create a pool", async function () {
    await dex.createPool(await tokenA.getAddress(), await tokenB.getAddress());
    const poolId = await dex.getPoolId(await tokenA.getAddress(), await tokenB.getAddress());
    const pool = await dex.pools(poolId);
    expect(pool.exists).to.be.true;
  });

  // Add more tests as needed
});