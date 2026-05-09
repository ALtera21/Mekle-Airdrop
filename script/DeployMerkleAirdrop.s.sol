// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {MerkleAirdrop} from "../src/MerkleAirdrop.sol";
import {BagelToken} from "../src/BagelToken.sol";
import {Script} from "forge-std/Script.sol";

contract DeployMerkleAirdrop is Script {
    
    bytes32 private root = 0xaa5d581231e596618465a56aa0f5870ba6e20785fe436d5bfb82b08662ccc7c4;
    uint256 AMOUNT_TO_CLAIM = 25e18;
    uint256 AMOUNT_TO_SEND = 4 * AMOUNT_TO_CLAIM;

    function deployMerkleAirdrop() public returns (MerkleAirdrop, BagelToken) {
        
        vm.startBroadcast();
        BagelToken token = new BagelToken();
        MerkleAirdrop airdrop = new MerkleAirdrop(root, IERC20(address(token)));
        token.mint(address(airdrop), AMOUNT_TO_SEND);
        vm.stopBroadcast();
        return (airdrop, token);
    }
    
    function run() external returns (MerkleAirdrop, BagelToken) {
        return deployMerkleAirdrop();
    }
}
