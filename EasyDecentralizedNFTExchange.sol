// SPDX-License-Identifier: GPL v3
//Easy Decentralized NFT Exchange
//Aiming to achieve both decentralization and practicality.
/// Copyright (c) 2026 _zero
pragma solidity ^0.8.24;

interface IERC721 {
    function ownerOf(uint256 tokenId) external view returns (address);
    function transferFrom(address from, address to, uint256 tokenId) external;
    function getApproved(uint256 tokenId) external view returns (address operator);
    function approve(address to, uint256 tokenId) external;
}

contract Exchange{

    address public collection;
    address public ExchangeOwner;

    uint256 public feeRate; //feeRate <= 30%
    uint256 public constant FEE_BASE = 10000;

    bool private locked;
    bool public ExchangeLock;

    mapping(uint=>uint) public sellinfo;//nft id => price
    mapping(uint=>bool) public sellflag;//nft id => flag
    mapping(uint=>address) public seller;//nft id => seller address
    mapping(uint => bool) public blacklist;//nft id => flag

    event sellEvent(uint indexed nftid,address indexed user,uint price);

    event buyEvent(uint indexed nftid,address indexed user,uint price);

    event cancelEvent(uint indexed nftid,address indexed user);

    constructor(address c,address eo,uint fr) {
        require(fr <= 3000);
        require(c != address(0));
        require(eo != address(0));
        collection = c;
        ExchangeOwner = eo;
        feeRate = fr;
    }

    modifier nonReentrant() {
        require(locked == false);
        locked = true;
        _;
        locked = false;
    }

    function sell(uint256 tokenId, uint price) public nonReentrant {
        require(msg.sender == IERC721(collection).ownerOf(tokenId));
        require(IERC721(collection).getApproved(tokenId) == address(this));
        require(blacklist[tokenId] == false);
        require(ExchangeLock == false);

        sellinfo[tokenId] = price;
        sellflag[tokenId] = true;
        seller[tokenId] = msg.sender;

        emit sellEvent(tokenId,msg.sender,price);
    }

    function buy(uint256 tokenId) public nonReentrant payable {
        require(sellflag[tokenId] == true);
        require(msg.value == sellinfo[tokenId]);
        require(blacklist[tokenId] == false);
        require(seller[tokenId] == IERC721(collection).ownerOf(tokenId));
        require(IERC721(collection).getApproved(tokenId) == address(this));
        require(ExchangeLock == false);

        address selleruser = seller[tokenId];
        uint price = sellinfo[tokenId];

        // fee calculate
        uint256 fee = price * feeRate / FEE_BASE;
        uint256 sellerAmount = price - fee;

        sellflag[tokenId] = false;
        sellinfo[tokenId] = 0;
        seller[tokenId] = address(0);

        IERC721(collection).transferFrom(selleruser,msg.sender,tokenId);

        if (fee > 0) {
            (bool feeSuccess, ) = ExchangeOwner.call{value: fee}("");
            require(feeSuccess);
        }
        
        (bool success, ) = selleruser.call{value: sellerAmount}("");
        require(success);

        emit buyEvent(tokenId,msg.sender,price);

    }

    function cancel(uint256 tokenId) public nonReentrant {
        require(sellflag[tokenId] == true);
        require(msg.sender ==  seller[tokenId]);

        sellflag[tokenId] = false;
        sellinfo[tokenId] = 0;
        seller[tokenId] = address(0);
        
        emit cancelEvent(tokenId,msg.sender);

    }

    function blacklistSet(uint256 tokenId,bool fl) public {
        require(msg.sender ==  ExchangeOwner);
        blacklist[tokenId] = fl;

    }

    function ExchangeFlag(bool fl) public {
        require(msg.sender ==  ExchangeOwner);
        ExchangeLock = fl;
    }

    function changeOwner(address NewOwner) public {
        require(msg.sender ==  ExchangeOwner);
        require(NewOwner != address(0));
        ExchangeOwner = NewOwner;

    }

}



contract ExchangeCreator {

    mapping(Exchange=>bool) public created;

    event createEvent(address indexed creator,Exchange indexed exadd,address indexed collection,uint256 feeRate);

   function Create(address cadd,uint frnum) public returns (Exchange tokenAddress){
        Exchange temp = new Exchange(cadd,msg.sender,frnum);
        created[temp] = true;
        emit createEvent(msg.sender,temp,cadd,frnum);
        return temp;
    }

}
