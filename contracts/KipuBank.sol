// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

contract KipuBank {
/*///////////////////////////////////
           State variables
///////////////////////////////////*/

    /// @notice Límite máximo por retiro individual (wei).
    uint256 public immutable i_withdrawLimit;

    /// @notice Tope global de ETH aceptable en el contrato (wei).
    uint256 public immutable i_bankCap;

    /// @notice Saldo por usuario (vaults personales).
    mapping(address => uint256) private s_balances;

    /// @notice Número de depósitos por usuario.
    mapping(address => uint256) public s_depositCountPerUser;

    /// @notice Número de retiros por usuario.
    mapping(address => uint256) public s_withdrawCountPerUser;

    /// @notice Total ETH almacenado en el contrato.
    uint256 public s_totalBankBalance;

    /// @notice Contadores globales.
    uint256 public s_totalDeposits;
    uint256 public s_totalWithdrawals;

    /// @dev Reentrancy guard (0 = locked, 1 = unlocked).
    uint256 private s_locked = 1;

/*///////////////////////////////////
               Events
///////////////////////////////////*/

    /// @notice Emitido cuando un usuario deposita ETH en su bóveda.
    event Deposit(address indexed user, uint256 amount, uint256 totalBalance);

    /// @notice Emitido cuando un usuario retira ETH de su bóveda.
    event Withdraw(address indexed user, uint256 amount, uint256 totalBalance);

/*///////////////////////////////////
               Errors
///////////////////////////////////*/

    error Err_ZeroDeposit();
    error Err_BankCapExceeded(uint256 requested, uint256 available);
    error Err_WithdrawLimitExceeded(uint256 requested, uint256 limit);
    error Err_InsufficientBalance(uint256 requested, uint256 balance);
    error Err_TransferFailed();
    error Err_InvalidBankCap();
    error Err_InvalidWithdrawLimit();
    error Err_PleaseUseDeposit();
    error Err_Reentrant();

/*///////////////////////////////////
            Modifiers
///////////////////////////////////*/

    /// @dev Previene ataques de reentrada.
    modifier nonReentrant() {
        if (s_locked == 0) revert Err_Reentrant();
        s_locked = 0;
        _;
        s_locked = 1;
    }

/*///////////////////////////////////
            Functions
///////////////////////////////////*/

/*/////////////////////////
        constructor
/////////////////////////*/

    constructor(uint256 _bankCap, uint256 _withdrawLimit) {
        if (_bankCap == 0) revert Err_InvalidBankCap();
        if (_withdrawLimit == 0) revert Err_InvalidWithdrawLimit();
        i_bankCap = _bankCap;
        i_withdrawLimit = _withdrawLimit;
    }

/*/////////////////////////
     Receive&Fallback
/////////////////////////*/

    receive() external payable {
        revert Err_PleaseUseDeposit();
    }

    fallback() external payable {
        revert Err_PleaseUseDeposit();
    }

/*/////////////////////////
        external
/////////////////////////*/

    /// @notice Deposita ETH en la bóveda del remitente.
    /// @dev Usa checks-effects-interactions y errores personalizados.
    function deposit() external payable {
        if (msg.value == 0) revert Err_ZeroDeposit();

        uint256 available = i_bankCap - s_totalBankBalance;
        if (msg.value > available) revert Err_BankCapExceeded(msg.value, available);

        s_balances[msg.sender] += msg.value;
        s_totalBankBalance += msg.value;
        s_depositCountPerUser[msg.sender] += 1;
        s_totalDeposits += 1;

        emit Deposit(msg.sender, msg.value, s_balances[msg.sender]);
    }

    /// @notice Retira ETH desde la bóveda del usuario.
    function withdraw(uint256 amount) external nonReentrant {
        if (amount == 0) revert Err_ZeroDeposit();
        if (amount > i_withdrawLimit) revert Err_WithdrawLimitExceeded(amount, i_withdrawLimit);

        uint256 userBalance = s_balances[msg.sender];
        if (amount > userBalance) revert Err_InsufficientBalance(amount, userBalance);

        s_balances[msg.sender] = userBalance - amount;
        s_totalBankBalance -= amount;
        s_withdrawCountPerUser[msg.sender] += 1;
        s_totalWithdrawals += 1;

        _safeTransfer(payable(msg.sender), amount);
        emit Withdraw(msg.sender, amount, s_balances[msg.sender]);
    }

/*/////////////////////////
        private
/////////////////////////*/

    /// @dev Envía ETH de forma segura usando call.
    function _safeTransfer(address payable to, uint256 amount) private {
        (bool success, ) = to.call{value: amount}("");
        if (!success) revert Err_TransferFailed();
    }

/*/////////////////////////
      View & Pure
/////////////////////////*/

    function getBalance(address user) external view returns (uint256) {
        return s_balances[user];
    }

    function availableBankSpace() external view returns (uint256) {
        return i_bankCap - s_totalBankBalance;
    }
}
