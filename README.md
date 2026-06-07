# 🏧 ATM Machine — x86 Assembly

A simulated ATM machine written in x86 16-bit Assembly (MASM/TASM), targeting DOS. It supports two roles — bank customer and bank employee — with PIN-protected login, balance checking, cash withdrawal, and deposit.

---

## Features

- **Dual-role login** — separate authentication for customers and bank employees
- **PIN verification** — 5-digit ID and 5-digit password required for both roles
- **Withdraw** — deduct an amount from your balance (single-digit, max 9)
- **Deposit** — add funds to your balance with a maximum balance cap of 9
- **Balance inquiry** — view current balance for any user account
- **Employee portal** — bank employees can look up the balance of any customer by ID
- **Continue / Exit prompt** — after each session, choose to return to the main menu or quit
- **Screen clearing** — uses BIOS interrupt `INT 10H` to clear the screen between screens

---

## Getting Started

### Requirements

This is a 16-bit DOS program. You need one of the following to assemble and run it:

- [DOSBox](https://www.dosbox.com/) — recommended for running on modern systems
- [TASM](https://en.wikipedia.org/wiki/Turbo_Assembler) (Turbo Assembler) or [MASM](https://en.wikipedia.org/wiki/Microsoft_Macro_Assembler) (Microsoft Macro Assembler)
- [EMU8086](https://emu8086-microprocessor-emulator.en.softonic.com/) — easiest option for beginners, assembles and runs in one click

### Assemble & Run with TASM + DOSBox

```bash
# Assemble
TASM ATM.asm

# Link
TLINK ATM.obj

# Run
ATM.exe
```

### Assemble & Run with MASM

```bash
MASM ATM.asm;
LINK ATM.obj;
ATM.exe
```

### Run with EMU8086

1. Open `ATM.asm` in EMU8086
2. Click **Compile and Run**

---

## Demo Credentials

### Customers

| User # | ID    | Password |
| ------ | ----- | -------- |
| 1      | 12345 | 11111    |
| 2      | 23456 | 22222    |
| 3      | 34567 | 33333    |
| 4      | 45678 | 44444    |
| 5      | 56789 | 55555    |

### Bank Employees

| Employee # | ID    | Password |
| ---------- | ----- | -------- |
| 1          | 98765 | 99999    |
| 2          | 87654 | 88888    |
| 3          | 76543 | 77777    |
| 4          | 65432 | 66666    |
| 5          | 54321 | 55555    |

> **Note:** Balances and credentials are hardcoded in the `.DATA` segment. There is no persistent storage — changes reset when the program exits.

---

## How It Works

### Main Menu

```
WELCOME TO ABC BANK
PLEASE CHOOSE YOUR ROLE:
1. USER
2. BANK EMPLOYEE
```

### Customer Flow

1. Enter your 5-digit ID
2. Enter your 5-digit password
3. Choose an action:
   - **1. Withdraw** — enter an amount (0–9); fails if balance is insufficient
   - **2. Deposit** — enter an amount (0–9); fails if it would exceed the max balance of 9
   - **3. Check Balance** — displays your current balance
   - **4. Exit** — return to the main menu

### Employee Flow

1. Enter your 5-digit employee ID
2. Enter your 5-digit employee password
3. Enter a customer's ID to view their balance

---

## Code Structure

The entire program lives in a single file, `ATM.asm`, organized as follows:

| Section           | Contents                                                                        |
| ----------------- | ------------------------------------------------------------------------------- |
| `.DATA`           | Display messages, input buffer, user/employee IDs, passwords, and balance array |
| `.CODE / MAIN`    | Main logic — role selection, login, and menu routing                            |
| `CLEAR_SCREEN`    | BIOS `INT 10H` scroll call to blank the display                                 |
| `NEW_LINE`        | Outputs CR+LF via `INT 21H`                                                     |
| `GET_5_CHARS`     | Reads exactly 5 characters from keyboard into `INPUT_BUFFER`                    |
| `COMPARE_STRINGS` | Compares two 5-byte strings using a loop; sets flags for branch decisions       |
| `WAIT_KEY`        | Displays "Press any key to continue..." and waits for input                     |

---

## Limitations

- Balances are single-digit (0–9) — no multi-digit arithmetic
- Data is not saved to disk; all state is lost on exit
- Input is not masked (passwords are visible as typed)
- No account lockout after failed login attempts
- Hardcoded for exactly 5 users and 5 employees

---

## Technical Notes

- Targets the **8086/8088** instruction set with the **small memory model**
- Uses **DOS INT 21H** for character I/O and string display
- Uses **BIOS INT 10H** for screen clearing
- Written for **TASM/MASM** syntax with `.MODEL SMALL` and `.STACK 100H`
