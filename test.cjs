const assert=require('node:assert/strict');
const {ethers}=require('ethers');
const fs=require('node:fs');
const salt=ethers.id('202160170').slice(2,10);assert.equal(salt,'90659977');assert.equal(3%5,3);
const data={credentialID:'CRED-G03-001',studentName:'Sara Ahmed',degree:'Bachelor of Science',program:'Software Engineering',graduationDate:'2026-06-01',gpa:'3.75'};
const hash=d=>ethers.id(salt+JSON.stringify(d));const h=hash(data);assert.equal(h,'0xb5eff5bb24abb00b5d7e9dc61f2f9366917db5942adadea907238747e9e4de28');assert.notEqual(hash({...data,gpa:'4.00'}),h);assert.notEqual(hash({...data,credentialID:'CRED-G03-002'}),h);
(async()=>{const wallet=ethers.Wallet.createRandom();const sig=await wallet.signMessage(ethers.getBytes(h));assert.equal(ethers.verifyMessage(ethers.getBytes(h),sig),wallet.address);assert.notEqual(ethers.verifyMessage(ethers.getBytes(hash({...data,gpa:'4.00'})),sig),wallet.address);const input=JSON.parse(fs.readFileSync('compilerInput.json'));assert.equal(fs.readFileSync('contracts/AcademicCredential.sol','utf8'),input.sources['contracts/AcademicCredential.sol'].content);console.log('Group, hashing, signature and source consistency tests passed.');})().catch(e=>{console.error(e);process.exitCode=1});
