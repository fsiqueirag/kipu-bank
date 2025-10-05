# 🏦 KipuBank

KipuBank es un contrato inteligente en Solidity que actúa como un **banco descentralizado simple**, donde cada usuario puede **depositar y retirar ETH** de su propia bóveda.  

---

## 📘 Descripción

El contrato **KipuBank** permite a los usuarios:

- Depositar ETH en su bóveda personal.  
- Retirar ETH, respetando un **límite máximo por retiro individual (`i_withdrawLimit`)**.  
- Consultar su saldo individual.  
- Ver cuánto espacio queda disponible hasta alcanzar el **tope global de ETH del banco (`i_bankCap`)**.   

---

## ⚙️ Instrucciones de despliegue (Remix)

1. Abrir [Remix IDE](https://remix.ethereum.org).  
2. Crear un nuevo archivo llamado `KipuBank.sol` y pegar el contenido del contrato.  
3. En la pestaña **Solidity Compiler**:
   - Seleccionar la versión `0.8.30`.
   - Hacer clic en **Compile KipuBank.sol**.  
4. En la pestaña **Deploy & Run Transactions**:
   - Elegir el entorno de ejecución (por ejemplo, **Injected Provider** si usás MetaMask, o **Remix VM** para pruebas).  
   - En los parámetros del constructor ingresar:
     - `_bankCap`: el tope total de ETH aceptado en el contrato (por ejemplo `100 ether`).  
     - `_withdrawLimit`: el límite máximo por retiro individual (por ejemplo `1 ether`).  
   - Hacer clic en **Deploy**.  
5. Una vez desplegado, podrás ver el contrato en la sección **Deployed Contracts**.  

---

## 💬 Cómo interactuar con el contrato

### 🔹 Depositar ETH
- Usar la función `deposit()`.
- En Remix, escribir en el campo **Value** la cantidad de ETH a depositar.
- Hacer clic en **transact**.  
- Se emitirá un evento `Deposit` con los datos del usuario, el monto y el nuevo saldo.

### 🔹 Retirar ETH
- Usar la función `withdraw(uint256 amount)`.
- Ingresar el monto que querés retirar (en wei).
- Hacer clic en **transact**.
- Se emitirá un evento `Withdraw` si la operación fue exitosa.

⚠️ Si el monto supera tu saldo o el límite de retiro, la transacción se revertirá con un error.

### 🔹 Consultar saldo
- Usar `getBalance(address user)`.
- Ingresar la dirección del usuario (o la tuya) para ver el saldo actual.

### 🔹 Consultar espacio disponible del banco
- Llamar a `availableBankSpace()` para saber cuánto ETH puede seguir aceptando el contrato antes de alcanzar el `i_bankCap`.
