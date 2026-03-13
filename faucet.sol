// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

contract Faucet {
    address public owner;
    uint256 public withdrawAmount = 0.01 ether;
    uint256 public lockTime = 1 minutes;

    mapping(address => uint256) public nextAccessTime;

    event Withdrawal(address indexed to, uint256 amount);
    event Deposit(address indexed from, uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this");
        _;
    }

    constructor() payable {
        owner = msg.sender;
    }

    // Fungsi untuk meminta ETH dari faucet
    function requestTokens() public {
        require(
            block.timestamp >= nextAccessTime[msg.sender],
            "Cooldown: Coba lagi nanti"
        );
        require(
            address(this).balance >= withdrawAmount,
            "Faucet kosong, tidak ada ETH tersisa"
        );

        nextAccessTime[msg.sender] = block.timestamp + lockTime;

        (bool sent, ) = payable(msg.sender).call{value: withdrawAmount}("");
        require(sent, "Gagal mengirim ETH");

        emit Withdrawal(msg.sender, withdrawAmount);
    }

    // Fungsi untuk mengisi ulang faucet (deposit ETH)
    function deposit() public payable {
        require(msg.value > 0, "Harus mengirim ETH");
        emit Deposit(msg.sender, msg.value);
    }

    // Cek saldo faucet
    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }

    // Owner bisa ubah jumlah withdraw
    function setWithdrawAmount(uint256 _amount) public onlyOwner {
        withdrawAmount = _amount;
    }

    // Owner bisa ubah waktu cooldown
    function setLockTime(uint256 _minutes) public onlyOwner {
        lockTime = _minutes * 1 minutes;
    }

    // Owner bisa tarik semua ETH dari faucet
    function withdrawAll() public onlyOwner {
        uint256 balance = address(this).balance;
        require(balance > 0, "Tidak ada ETH untuk ditarik");
        (bool sent, ) = payable(owner).call{value: balance}("");
        require(sent, "Gagal menarik ETH");
    }

    // Agar kontrak bisa menerima ETH langsung
    receive() external payable {
        emit Deposit(msg.sender, msg.value);
    }
}