// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/**=======================================================================================================================
 * ?                                                     ABOUT
 * @author         : Altera21
 * @title          : BagelToken
 * @notice         : foundry.toml exclude_lints = ["mixed-case-variable", "screaming-snake-case-immutable", "unsafe-typecast", "mixed-case-function", "unwrapped-modifier-logic", "asm-keccak256"]
 *=======================================================================================================================**/

contract BagelToken is ERC20, Ownable{

    /**
     * =======================================================================================================================
     *                                                    FUNCTIONS
     *=======================================================================================================================*
     */

    constructor() ERC20("BagelToken", "BT") Ownable(msg.sender) {}

    /**
     * =======================================================================================================================
     *                                                    EXTERNAL
     *=======================================================================================================================*
     */

    function mint(address _to, uint256 _amount) external onlyOwner {
        _mint(_to, _amount);
    }

}
