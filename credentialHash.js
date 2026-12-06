
const { ethers } = require("ethers");

const salt = "90659977";

const credential = {
    credentialID: "CRED-G03-001",
    studentName: "Sara Ahmed",
    degree: "Bachelor of Science",
    program: "Software Engineering",
    graduationDate: "2026-06-01",
    gpa: "3.75"
};

const rawData = JSON.stringify(credential);
const saltedData = salt + rawData;

const credentialHash = ethers.keccak256(
    ethers.toUtf8Bytes(saltedData)
);

console.log("=== GROUP G03 ===");
console.log("Institution Code:", salt);
console.log("Credential ID:", credential.credentialID);
console.log("Raw Data:", rawData);
console.log("Salted Data:", saltedData);
console.log("Credential Hash:", credentialHash);
