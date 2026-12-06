// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
contract GroupParameters {
 string public studentID = "202160170";
 uint256 public groupNumber = 3;
 function getFullHash() public view returns(bytes32) { return keccak256(abi.encodePacked(studentID)); }
 function getInstitutionCode() public view returns(bytes4) { return bytes4(getFullHash()); }
 function getProgramIndex() public view returns(uint256) { return groupNumber % 5; }
}
