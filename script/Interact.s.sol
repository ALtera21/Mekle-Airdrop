// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Script} from "forge-std/Script.sol";
import {DevOpsTools} from "@foundry-devops/src/DevOpsTools.sol";
import {MerkleAirdrop} from "../src/MerkleAirdrop.sol";

contract ClaimAirdrop is Script {

    error Interact__ClaimAirdrop__InvalidSignatureLength(uint256 signatureLength);

    address CLAIMING_ADDRESS = 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266; //? the default anvil key

    uint256 CLAIMING_AMOUNT = 25e18;
    bytes32 PROOF1 = 0xd1445c931158119b00449ffcac3c947d028c0c359c34a6646d95962b3b55c6ad;
    bytes32 PROOF2 = 0xe5ebd1e1b5a5478a944ecab36a9a954ac3b6b8216875f6524caa7a1d87096576;
    bytes32[] proof = [PROOF1, PROOF2];
    bytes private SIGNATURE = hex"fbd2270e6f23fb5fe9248480c0f4be8a4e9bd77c3ad0b1333cc60b5debc511602a2a06c24085d8d7c038bad84edc53664c8ce0346caeaa3570afec0e61144dc11c";

    function run() external {
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("MerkleAirdrop", block.chainid);
        claimAirdrop(mostRecentlyDeployed);
    }
    
    function claimAirdrop(address _airdrop) public {
        vm.startBroadcast();
        // bytes32 digest = MerkleAirdrop(_airdrop).getMessage(CLAIMING_ADDRESS, CLAIMING_AMOUNT);
        // (uint8 v, bytes32 r, bytes32 s) = vm.sign(vm.envUint("DEFAULT_ANVIL_PRIV_KEY"), digest);
        (uint8 v, bytes32 r, bytes32 s) = splitSignature(SIGNATURE);
        MerkleAirdrop(_airdrop).claim(CLAIMING_ADDRESS, CLAIMING_AMOUNT, proof, v, r, s);
        vm.stopBroadcast();
    }

    function splitSignature(bytes memory _signature) public returns (uint8 v, bytes32 r, bytes32 s) {
        if(_signature.length != 65) {
            revert Interact__ClaimAirdrop__InvalidSignatureLength(_signature.length);
        }
        assembly ("memory-safe") {
            // r := mload(add(_signature, 0x20))
            // s := mload(add(_signature, 0x40))
            // v := byte(0, mload(add(_signature, 0x60)))
            r := mload(add(_signature, 32))
            s := mload(add(_signature, 64))
            v := byte(0, mload(add(_signature, 96)))
        }
    }
}
