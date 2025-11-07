import { expect } from "chai";
import { network } from "hardhat";

const { ethers } = await network.connect();

describe("CreditScore", () => {
  async function deployFixture() {
    const [admin, oracle, user, stranger] = await ethers.getSigners();
    const Factory = await ethers.getContractFactory("CreditScore");
    const contract = await Factory.deploy(admin.address);
    await contract.waitForDeployment();

    await contract.connect(admin).grantRole(await contract.ORACLE_ROLE(), oracle.address);

    return { contract, admin, oracle, user, stranger };
  }

  describe("Deployment", () => {
    it("sets admin and oracle roles", async () => {
      const { contract, admin } = await deployFixture();
      expect(await contract.hasRole(await contract.DEFAULT_ADMIN_ROLE(), admin.address)).to.be.true;
      expect(await contract.hasRole(await contract.ADMIN_ROLE(), admin.address)).to.be.true;
    });
  });

  describe("Profile Initialization", () => {
    it("creates a new profile", async () => {
      const { contract, oracle, user } = await deployFixture();

      await expect(contract.connect(oracle).initializeProfile(user.address))
        .to.emit(contract, "ProfileCreated")
        .withArgs(user.address, 500);

      const profile = await contract.getProfile(user.address);
      expect(profile.score).to.equal(500);
      expect(profile.userId).to.not.equal(0);
      expect(profile.riskLevel).to.equal(7);
    });

    it("prevents duplicate initialization", async () => {
      const { contract, oracle, user } = await deployFixture();
      await contract.connect(oracle).initializeProfile(user.address);

      await expect(contract.connect(oracle).initializeProfile(user.address)).to.be.revertedWith(
        "CreditScore: already initialized"
      );
    });
  });

  describe("DeFi Activity Updates", () => {
    it("adds transaction data and recalculates score", async () => {
      const { contract, oracle, user } = await deployFixture();
      await contract.connect(oracle).initializeProfile(user.address);

      await expect(contract.connect(oracle).addDeFiActivity(user.address, 50, ethers.parseEther("1")))
        .to.emit(contract, "ScoreUpdated");

      const profile = await contract.getProfile(user.address);
      expect(profile.score).to.be.greaterThan(500);
      expect(profile.hasDeFiActivity).to.be.true;
    });

    it("blocks non-oracle updates", async () => {
      const { contract, user, stranger } = await deployFixture();
      await expect(contract.connect(stranger).addDeFiActivity(user.address, 1, 100)).to.be.revertedWith(
        "CreditScore: not oracle"
      );
    });
  });

  describe("Provider Score Updates", () => {
    it("adds a provider score and recalculates", async () => {
      const { contract, oracle, user } = await deployFixture();
      await contract.connect(oracle).initializeProfile(user.address);

      await expect(contract.connect(oracle).addProviderScore(user.address, "experian", 720))
        .to.emit(contract, "ScoreUpdated");

      const profile = await contract.getProfile(user.address);
      expect(profile.hasOffChainData).to.be.true;
      expect(profile.score).to.be.greaterThan(500);
    });

    it("rejects invalid score range", async () => {
      const { contract, oracle, user } = await deployFixture();
      await contract.connect(oracle).initializeProfile(user.address);
      await expect(contract.connect(oracle).addProviderScore(user.address, "equifax", 900)).to.be.revertedWith(
        "CreditScore: invalid range"
      );
    });
  });

describe("Admin Controls", () => {
  it("pauses and unpauses contract", async () => {
    const { contract, admin, oracle, user } = await deployFixture();

    await contract.connect(admin).pause();
    expect(await contract.paused()).to.be.true;

    // OpenZeppelin 5+ uses custom errors for pause checks
    await expect(contract.connect(oracle).initializeProfile(user.address))
    .to.be.revertedWithCustomError(contract, "EnforcedPause");

    await contract.connect(admin).unpause();
    expect(await contract.paused()).to.be.false;
  });
});
});

