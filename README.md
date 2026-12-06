# CredVerify | ICS 440 | Group G03
KFUPM ID: 202160170. Institution: KFUPM-90659977. Program: Software Engineering.

## Setup
You need Node.js, Python 3, Chrome and MetaMask. Extract this folder, open a terminal in it and run `npm ci`, then `npm start`. Open http://127.0.0.1:8000/ in Chrome and leave the server running. In MetaMask, select Sepolia (chain ID 11155111). QR generation loads QRCode.js from a CDN, so you need an internet connection. The source code contains no private keys and needs none.

## Existing deployment
https://sepolia.etherscan.io/address/0xf4a4b36ce9ff7484ef93dd46d0b57c59f8abfa77
The Solidity file is copied unchanged from compilerInput.json (Solidity 0.8.34, Cancun, optimizer disabled, OpenZeppelin 5.2.0). If you need the contract in Remix, import it and point Remix at the existing address. Do not redeploy. GroupParameters.sol reproduces the group derivation. The first sample credential, CRED-G03-001, is permanently revoked.

## Recorded demonstration
1. Open the Institution portal and connect the original institution wallet. Pick an unused ID (for example CRED-G03-004), then enter fictional student data and the student wallet address. Sign, then Issue. Confirm the Sepolia transaction and check the status and the explorer link.
2. Open the Verification portal and enter exactly the same ID and data. Verify and look at the history. Change the GPA and check that verification fails, then put the GPA back. Generate and download the QR code, upload it to decode the ID, and verify again. The project operator reported that camera scanning worked and recorded it on video.
3. Paid verification: if you can, use a separate funded test wallet. Confirm the displayed fee plus gas, then inspect the VerificationPaid event. Free verification is still available.
4. Go back to the Institution portal, enter the issued ID in the separate Revoke Credential section, revoke it and confirm. Verify again: active and authentic should now both be false. Revocation cannot be undone, so keep an unused ID for the live demo.

## Tests and limitations
`npm test` runs deterministic checks of the group parameters, hashing, signatures and source consistency.

What was tested on Sepolia, and when:
- The original contract and the verification and QR upload workflow, before this update.
- Portal issuance, revocation, history and paid verification, before the guided forms update.
- Guided verification, empty fields, invalid GPA and tampering, afterwards, in the browser.

Limitations:
- The salt keeps groups apart, but it is public, so it cannot stop someone guessing low-entropy data.
- The QR code holds only the ID; the verifier must supply the original credential data.
- The issuer wallet is the single trust anchor.
- The signature covers the credential hash, not the holder address or the deployment domain.
- Do not use real student data.

The first dependency install reported two high-severity advisories. An override now pins ws to 8.23.1, and on December 5, 2026 the operator reported zero vulnerabilities from `npm audit` and a passing `npm test`. Run the audit again before use. The versions are fixed so the build can be reproduced; that does not make them certified secure.

## Guided forms update
Both portals now open with empty input fields; the contract's program stays fixed. Enter the GPA exactly as it was written at issuance, because 3.75 and 3.750 produce different hashes. QR decoding fills in the ID only, so complete the other fields before verifying. The guided forms were tested in the browser, but the issuance and revocation transactions shown in the report were made with the previous version of the UI. Repeat the browser tests before recording. This update involved no new deployment and no new transactions.

## Sepolia RPC troubleshooting
If the default RPC is down, choose another Sepolia RPC in MetaMask (chain ID 11155111). PublicNode worked during testing. Do not change the contract address.
