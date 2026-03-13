// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract Faucet {
    // Jumlah ETH yang akan dikirimkan setiap kali fungsi dipanggil (0.01 ETH)
    uint256 public withdrawAmount = 10000000000000000; 

    // Fungsi khusus agar contract ini bisa menerima kiriman ETH
    receive() external payable {}

    // Fungsi utama untuk meminta ETH dari faucet
    function requestTokens() public {
        // Cek apakah saldo faucet masih cukup
        require(address(this).balance >= withdrawAmount, "Saldo Faucet tidak mencukupi");
        
        // Kirim ETH ke alamat yang memanggil fungsi ini
        (bool success, ) = payable(msg.sender).call{value: withdrawAmount}("");
        require(success, "Gagal mengirim ETH");
    }
}