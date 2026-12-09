// SPDX-License-Identifier: GPLv3
//NFT for testing EasyDecentralizedNFTExchange
/// Copyright (c) 2026 _zero
pragma solidity ^0.8.24;
import "https://github.com/OpenZeppelin/openzeppelin-contracts/blob/v5.7.0/contracts/access/Ownable.sol";
import "https://github.com/OpenZeppelin/openzeppelin-contracts/blob/v5.7.0/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "https://github.com/OpenZeppelin/openzeppelin-contracts/blob/v5.7.0/contracts/utils/Strings.sol";

contract erc8048NFT is ERC721URIStorage,Ownable {
    constructor(string memory name,string memory sym,address creator) ERC721(name,sym) Ownable(creator) {
        _nextTokenId = 1;
    }

    uint256 private _nextTokenId;
    
    mapping(uint => mapping(string =>bytes)) private metadatas;

    mapping(uint => bool) public nftdatalock;

    event MetadataSet(uint256 indexed tokenId, string indexed indexedKey, string key, bytes value);

    //I intentionally made it possible for people other than the collection owner to mint.
    function createNFT() public returns (uint256) {
        
        uint256 tokenId = _nextTokenId++;
        _mint(msg.sender, tokenId);

        bytes memory temp = bytes('{"name":"onchain:?key=name","description":"onchain:?key=desc","image":"onchain:image/svg+xml?key=svg"}');
                
            metadatas[tokenId]["metadata_uri"] = temp;
            emit MetadataSet(tokenId, "metadata_uri", "metadata_uri", temp);

            metadatas[tokenId]["name"] = bytes("sample");
            emit MetadataSet(tokenId, "name", "name", bytes("sample"));

            metadatas[tokenId]["desc"] = bytes("sample");
            emit MetadataSet(tokenId, "desc", "desc", bytes("sample"));

            _setTokenURI(tokenId, "onchain:application/json?key=metadata_uri");
            
        return tokenId;
    }


    function metadata(uint256 tokenId, string calldata key) public view returns (bytes memory){

        if (keccak256(bytes(key)) == keccak256(bytes("svg"))){
            return bytes(string.concat(
                '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 300 300">',
                '<rect width="300" height="300" fill="white"/>',
                '<text x="150" y="150" text-anchor="middle" ',
                'dominant-baseline="middle" font-size="32" fill="black">',
                Strings.toString(tokenId),
                '</text></svg>'
            ));

        }else{
            return metadatas[tokenId][key];
        }
        
    }

    

     function supportsInterface(bytes4 interfaceID) override public view returns (bool){
        if(interfaceID ==  0xdf670be1 || interfaceID == 0x01ffc9a7){
            return true;
        }

        return super.supportsInterface(interfaceID);

    }

    

}





