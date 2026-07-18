#include <iostream>
#include <vector>
#include <queue>
#include <fstream>
#include <unordered_map>

using charHashMap = std::unordered_map<char, std::string>;

struct HuffmanNode{
    char character;
    int frequency;
    HuffmanNode* leftChild;
    HuffmanNode* rightChild;

    HuffmanNode(char newChar, int freq) :
        character(newChar), frequency(freq), leftChild(nullptr), rightChild(nullptr) {};

    HuffmanNode(HuffmanNode* left, HuffmanNode* right) :
        character('\0'), frequency(left->frequency+right->frequency), leftChild(left), rightChild(right) {};

    HuffmanNode() :
        character('\0'), frequency(0), leftChild(nullptr), rightChild(nullptr) {};

    bool isLeaf() const { return ((leftChild == nullptr) && (rightChild == nullptr));}

    HuffmanNode(const HuffmanNode& node){
        character = node.character;
        frequency = node.frequency;
        
        leftChild  = (node.leftChild)  ? new HuffmanNode(*node.leftChild)  : nullptr;
        rightChild = (node.rightChild) ? new HuffmanNode(*node.rightChild) : nullptr;
    }

    ~HuffmanNode(){
        delete leftChild;
        delete rightChild;
    }
};

struct HuffmanNodeComparator{
    bool operator()(const HuffmanNode* nodeA, const HuffmanNode* nodeB) {
        return nodeA->frequency > nodeB->frequency;
    }
};

HuffmanNode* buildTree(std::vector<HuffmanNode*>& huffmanNodes){
    if(huffmanNodes.empty()) return nullptr;

    std::priority_queue<HuffmanNode*, std::vector<HuffmanNode*>, HuffmanNodeComparator> minHeap;
    for(HuffmanNode* node : huffmanNodes) minHeap.push(node);

    while(minHeap.size() > 1){
        HuffmanNode* firstMinimumNode  = minHeap.top(); minHeap.pop();
        HuffmanNode* secondMinimumNode = minHeap.top(); minHeap.pop();

        HuffmanNode* newNode = new HuffmanNode(firstMinimumNode, secondMinimumNode);
        minHeap.push(newNode);
    }

    HuffmanNode* rootNode = minHeap.top(); minHeap.pop();
    return rootNode;
}

void getHuffmanCodes(HuffmanNode* root, charHashMap& charMap, std::string path = ""){
    if(!root) return;

    if(root->isLeaf()) charMap[root->character] = path;

    getHuffmanCodes(root->leftChild, charMap, path+"0");
    getHuffmanCodes(root->rightChild, charMap, path+"1");
}

std::vector<HuffmanNode*> getFrequencies(std::fstream& inFile){
    char character;
    std::unordered_map<char, long long int> hashMap;
    std::vector<HuffmanNode*> charFrequencies;

    while(inFile >> std::noskipws >> character){
        if(hashMap.find(character) != hashMap.end()) hashMap[character]++;
        else hashMap[character] = 1;
    }

    for(auto pair : hashMap) charFrequencies.push_back(new HuffmanNode(pair.first, pair.second));
    return charFrequencies;
}

class BitWriter{
private:
    std::ofstream& outFile;
    unsigned long long accumulator;
    unsigned short int bitCount;
    charHashMap charMap;

public:
    BitWriter(std::ofstream& outputFile, const charHashMap& hashMap) : 
    outFile(outputFile), accumulator(0), bitCount(0), charMap(hashMap) {};
    
    void writeBits(std::fstream& inFile){
        char character;
        unsigned char nextByte;
        std::string code;
        int codeLen;

        while(inFile >> std::noskipws >> character){
            code = charMap[character];
            codeLen = code.length();

            for(auto bit : code){
                accumulator <<= 1;
                accumulator |= (bit == '1');
                bitCount++;

                if(bitCount >= 8){
                    bitCount -= 8;
                    nextByte = (accumulator >> bitCount);
                    outFile.put(nextByte); 
                }
            }
        }

        if(bitCount > 0){
            accumulator = accumulator << (8-bitCount);
            outFile.put((unsigned char)accumulator);
        }
    }
};

HuffmanNode* compressFile(std::string fileName){
    charHashMap charMap;
    std::fstream inFile(fileName);
    std::string outFileName = ("compressed_"+fileName);
    std::ofstream outFile(outFileName);

    std::vector<HuffmanNode*> inputs = getFrequencies(inFile);
    
    inFile.clear();
    inFile.seekg(0, std::ios::beg);
    
    HuffmanNode* root = buildTree(inputs);
    getHuffmanCodes(root, charMap);

    BitWriter writer(outFile, charMap);
    writer.writeBits(inFile);

    outFile.close();
    std::cout << "File compressed successfully.\n";
    return root;
}

int main(){
    std::string fileName;
    std::cin >> fileName;
    HuffmanNode* root;    

    root = compressFile(fileName);
}
