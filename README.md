# Assignment 04: ERC-20 Token (simple OpenZeppelin version)

Pakistani Rupee Token (PKRT). OpenZeppelin Wizard wali simple shakal:
`ERC20 + Ownable + ERC20Permit`, sirf owner mint kar sakta hai.

## Is version mein kya hai

```text
src/PKRT.sol            ERC20 + Ownable + ERC20Permit
script/DeployPKRT.s.sol deploy + 1,000 PKRT mint
test/PKRT.t.sol         6 test
lib/                    OpenZeppelin + forge-std andar bundled
```

**`forge install` bilkul nahi chalana.** Libraries zip ke andar pehle se hain.

## Pehle test chalao

```bash
cd 04-erc20-token-simple
forge test -vv
```

Expected: **6 passed; 0 failed**

## Sepolia deploy

`.env.example` ki copy bana kar `.env` banao aur sirf `PRIVATE_KEY` apni wali daalo. Private key kabhi chat ya GitHub par mat bhejna.

```bash
set -a; source .env; set +a
echo "$SEPOLIA_RPC_URL"
forge script script/DeployPKRT.s.sol --rpc-url "$SEPOLIA_RPC_URL" --broadcast --slow
```

Script do transaction bhejegi:

```text
1. PKRT deploy      owner tum hoge
2. mint(tum, 1000)  1,000 PKRT tumhein milenge
```

Output mein `TOKEN_ADDRESS=` aur `OWNER=` print honge. Woh dono line `.env` mein paste kar do.

## Assignment ke steps

Description: fungible token banao, do wallet ke darmiyan transfer karo,
phir `approve` aur `transferFrom` se doosre address ko limited amount
kharch karne do.

Deploy ke baad tumhare paas 1,000 PKRT honge. `.env` mein doosri wallet
ka address `WALLET_B=` aur teesri wallet ka address `SPENDER=` likh kar
dobara source karo:

```bash
set -a; source .env; set +a
```

### 1. Transfer: apni wallet se Wallet B ko 100 PKRT

```bash
cast send "$TOKEN_ADDRESS" "transfer(address,uint256)" "$WALLET_B" 100000000000000000000 --private-key "$PRIVATE_KEY" --rpc-url "$SEPOLIA_RPC_URL"
```

### 2. Approve: Spender ko sirf 30 PKRT kharch karne ki ijazat

```bash
cast send "$TOKEN_ADDRESS" "approve(address,uint256)" "$SPENDER" 30000000000000000000 --private-key "$PRIVATE_KEY" --rpc-url "$SEPOLIA_RPC_URL"
```

### 3. TransferFrom: Spender tumhari wallet se 30 PKRT apne naam kare

Ye command Spender ki wallet se chalegi, is liye us ki private key
`SPENDER_PRIVATE_KEY` mein honi chahiye:

```bash
cast send "$TOKEN_ADDRESS" "transferFrom(address,address,uint256)" "$OWNER" "$SPENDER" 30000000000000000000 --private-key "$SPENDER_PRIVATE_KEY" --rpc-url "$SEPOLIA_RPC_URL"
```

### 4. Balance check

```bash
cast call "$TOKEN_ADDRESS" "balanceOf(address)(uint256)" "$OWNER" --rpc-url "$SEPOLIA_RPC_URL"
cast call "$TOKEN_ADDRESS" "balanceOf(address)(uint256)" "$WALLET_B" --rpc-url "$SEPOLIA_RPC_URL"
cast call "$TOKEN_ADDRESS" "balanceOf(address)(uint256)" "$SPENDER" --rpc-url "$SEPOLIA_RPC_URL"
cast call "$TOKEN_ADDRESS" "allowance(address,address)(uint256)" "$OWNER" "$SPENDER" --rpc-url "$SEPOLIA_RPC_URL"
```

Expected: tumhare paas 870 PKRT, Wallet B ke paas 100 PKRT,
Spender ke paas 30 PKRT, aur allowance 0 reh jayegi.
