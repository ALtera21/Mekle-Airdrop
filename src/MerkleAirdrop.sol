// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

// import {BagelToken} from "./BagelToken.sol";
import {IERC20, SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {MerkleProof} from "@openzeppelin/contracts/utils/cryptography/MerkleProof.sol";
import {EIP712} from "@openzeppelin/contracts/utils/cryptography/EIP712.sol";
import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";

/**
 * =======================================================================================================================
 * ?                                                     ABOUT
 * @author         : ALtera21
 * @title          : Merkle Airdrop Contract
 * @notice         : foundry.toml exclude_lints = ["mixed-case-variable", "screaming-snake-case-immutable", "unsafe-typecast", "mixed-case-function", "unwrapped-modifier-logic", "asm-keccak256"]
 *=======================================================================================================================*
 */

contract MerkleAirdrop is EIP712{
    // some list of adderssses
    // allowe someone in the list to clam tokens
    // we wanted to pass in whatever ERC20 of our choosing (e.g. wanted to airdrop USDC)
    
    using SafeERC20 for IERC20;
    
    /**
     * =======================================================================================================================
     *                                                    TYPE DECLARATION
     *=======================================================================================================================*
     */

    struct AirdropClaim{
        address account; 
        uint256 amount;
    }

    /**
     * =======================================================================================================================
     *                                                    STATE VARIABLES
     *=======================================================================================================================*
     */

    address[] s_claimers;
    bytes32 private immutable i_merkleRoot;
    IERC20 private immutable i_airdropToken;
    mapping(address claimer => bool claimed) private s_hasClaimed;
    bytes32 private constant MESSAGE_TYPEHASH = keccak256("AirdropClaim(address account, uint256 amount)");

    /**
     * =======================================================================================================================
     *                                                    EVENTS
     *=======================================================================================================================*
     */

    event Claim(address account, uint256 amount);
    /**
     * =======================================================================================================================
     *                                                    ERRORS
     *=======================================================================================================================*
     */

    error MerkleAirdrop__InvalidProof();
    error MerkleAirdrop__AlreadyClaimed();
    error MerkleAirdrop__InvalidSignature();

    /**
     * =======================================================================================================================
     *                                                    FUNCTIONS
     *=======================================================================================================================*
     */

    constructor(bytes32 _merkleRoot, IERC20 _airdropToken) EIP712("MerkleAirdrop", "1") {
        i_merkleRoot = _merkleRoot;
        i_airdropToken = _airdropToken;
    }

    /**
     * =======================================================================================================================
     *                                                    EXTERNAL
     *=======================================================================================================================*
     */

    /**
     * =======================================================================================================================
     **                                                  claim
     *?  claim the airdrop token
     *@param _account the address that wanted to claim to
     *@param _amount the amount airdrop token to be claimed
     *@param _merkleProof the intermidiete hashes that are required to calculate the root
     *=======================================================================================================================*
     */

    function claim(address _account, uint256 _amount, bytes32[] calldata _merkleProof, uint8 _v, bytes32 _r, bytes32 _s) external { //? what happened if only claimed some of it? //? if error happened, what is the point of passing an amount manually as imputs?
        if(!_isValidSignature(_account, getMessage(_account, _amount), _v, _r, _s)) { //? the message is the digest
            revert MerkleAirdrop__InvalidSignature();
        }
        bytes32 leaf = keccak256(bytes.concat(keccak256(abi.encode(_account, _amount)))); //? hash it twice to avoid collisions
        if(!MerkleProof.verify(_merkleProof, i_merkleRoot, leaf)) {
            revert MerkleAirdrop__InvalidProof();
        }
        emit Claim(_account, _amount);
        if(s_hasClaimed[_account]) {
            revert MerkleAirdrop__AlreadyClaimed();
        }
        s_hasClaimed[_account] = true;
        i_airdropToken.safeTransfer(_account, _amount);
    }

    /**
     * =======================================================================================================================
     *                                                    PUBLIC
     *=======================================================================================================================*
     */

    function getMessage(address _account, uint256 _amount) public view returns(bytes32 digest) {
        digest = _hashTypedDataV4(
            keccak256(abi.encode(
                MESSAGE_TYPEHASH, AirdropClaim({account: _account, amount: _amount}) // aren't we supposed to hash the individual data? can we just hash the entire struct value and get the same result?
            )) //? remember, the message typehash is the keccak256("StuctName(string name, string version, uint256 amount)")
        );
    }

    /**
     * =======================================================================================================================
     *                                                    INTERNAL
     *=======================================================================================================================*
     */

    function _isValidSignature(address _account, bytes32 _digest, uint8 _v, bytes32 _r, bytes32 _s) internal pure returns (bool){
        (address actualSigner,,) = ECDSA.tryRecover(_digest, _v, _r, _s); //? we can of course just parse the enitre bytes signature into tryRecover instead of v,r,s
        return actualSigner == _account;
    }

    /**
     * =======================================================================================================================
     *                                                    EXTERNAL AND/OR PUBLIC GETTERS
     *=======================================================================================================================*
     */

    function getMerkleRoot() external view returns (bytes32) {
        return i_merkleRoot;
    }

    function getAirdropToken() external view returns (IERC20) {
        return i_airdropToken;
    } 
}
