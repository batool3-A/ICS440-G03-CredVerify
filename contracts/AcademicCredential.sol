
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts@5.2.0/utils/cryptography/ECDSA.sol";
import "@openzeppelin/contracts@5.2.0/utils/cryptography/MessageHashUtils.sol";

contract AcademicCredential {

    address public immutable institution;
    string public institutionName;
    string public constant instCode = "90659977";
    string public constant degreeProgram = "Software Engineering";

    uint256 public constant verificationFee = 0.0001 ether;

    struct Credential {
        bytes32 credentialHash;
        address holder;
        address issuer;
        uint256 issueDate;
        uint256 revocationDate;
        bool revoked;
        bool exists;
        bytes signature;
    }

    mapping(string => Credential) private credentials;

    event CredentialIssued(
        string credentialID,
        bytes32 credentialHash,
        address indexed holder,
        address indexed issuer,
        uint256 issueDate
    );

    event CredentialRevoked(
        string credentialID,
        uint256 revocationDate
    );

    event VerificationPaid(
        string credentialID,
        address indexed verifier,
        uint256 amount,
        bool valid
    );

    modifier onlyInstitution() {
        require(
            msg.sender == institution,
            "Only institution is authorized"
        );
        _;
    }

    constructor(string memory _institutionName) {
        require(
            keccak256(bytes(_institutionName)) ==
            keccak256(bytes("KFUPM-90659977")),
            "Incorrect institution name"
        );

        institution = msg.sender;
        institutionName = _institutionName;
    }

    // Verify the institution's digital signature
    function verifySignature(
        bytes32 credentialHash,
        bytes memory signature
    ) public view returns (bool) {

        bytes32 signedHash =
            MessageHashUtils.toEthSignedMessageHash(
                credentialHash
            );

        (
            address signer,
            ECDSA.RecoverError error,

        ) = ECDSA.tryRecover(signedHash, signature);

        return error == ECDSA.RecoverError.NoError
            && signer == institution;
    }

    // Issue a new credential
    function issueCredential(
        string memory credentialID,
        bytes32 credentialHash,
        address holderAddress,
        bytes memory signature
    ) external onlyInstitution {

        require(
            bytes(credentialID).length > 0,
            "Empty credential ID"
        );

        require(
            !credentials[credentialID].exists,
            "Credential already exists"
        );

        require(
            holderAddress != address(0),
            "Invalid holder address"
        );

        require(
            credentialHash != bytes32(0),
            "Invalid credential hash"
        );

        require(
            verifySignature(credentialHash, signature),
            "Invalid institution signature"
        );

        credentials[credentialID] = Credential({
            credentialHash: credentialHash,
            holder: holderAddress,
            issuer: msg.sender,
            issueDate: block.timestamp,
            revocationDate: 0,
            revoked: false,
            exists: true,
            signature: signature
        });

        emit CredentialIssued(
            credentialID,
            credentialHash,
            holderAddress,
            msg.sender,
            block.timestamp
        );
    }

    // Revoke a credential
    function revokeCredential(
        string memory credentialID
    ) external onlyInstitution {

        Credential storage c = credentials[credentialID];

        require(c.exists, "Credential not found");
        require(!c.revoked, "Already revoked");

        c.revoked = true;
        c.revocationDate = block.timestamp;

        emit CredentialRevoked(
            credentialID,
            block.timestamp
        );
    }

    // Free public verification
    function verifyCredential(
        string memory credentialID,
        bytes32 presentedHash
    ) public view returns (
        bool exists,
        bool active,
        bool hashMatches,
        bool signatureValid,
        bool authentic
    ) {

        Credential storage c = credentials[credentialID];

        if (!c.exists) {
            return (false, false, false, false, false);
        }

        exists = true;
        active = !c.revoked;
        hashMatches = c.credentialHash == presentedHash;

        signatureValid = verifySignature(
            c.credentialHash,
            c.signature
        );

        authentic =
            exists &&
            active &&
            hashMatches &&
            signatureValid;
    }

    // Retrieve credential metadata
    function getCredentialDetails(
        string memory credentialID
    ) external view returns (Credential memory) {

        require(
            credentials[credentialID].exists,
            "Credential not found"
        );

        return credentials[credentialID];
    }

    // BONUS: Paid verification
    function verifyWithFee(
        string memory credentialID,
        bytes32 presentedHash
    ) external payable returns (bool) {

        require(
            msg.value == verificationFee,
            "Incorrect verification fee"
        );

        (,,,, bool authentic) = verifyCredential(
            credentialID,
            presentedHash
        );

        emit VerificationPaid(
            credentialID,
            msg.sender,
            msg.value,
            authentic
        );

        (bool success,) = payable(institution).call{
            value: msg.value
        }("");

        require(success, "Fee transfer failed");

        return authentic;
    }
}
