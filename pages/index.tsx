import React, { useState } from 'react';

const Home: React.FC = () => {
  const [account, setAccount] = useState<string>('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string>('');

  const connectWallet = async () => {
    try {
      if (typeof (window as any).ethereum !== 'undefined') {
        const provider = (window as any).ethereum;
        const accounts = await provider.request({ method: 'eth_requestAccounts' });
        const account = accounts[0];
        setAccount(account);
      } else {
        setError('请安装MetaMask钱包');
      }
    } catch (err) {
      setError('连接钱包失败: ' + (err as Error).message);
    }
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-orange-50 to-red-100">
      <div className="container mx-auto px-4 py-8">
        <div className="max-w-4xl mx-auto">
          <div className="text-center mb-8">
            <h1 className="text-4xl font-bold text-gray-800 mb-4">
              🎰 机密抽奖系统
            </h1>
            <p className="text-lg text-gray-600">
              使用FHEVM构建的完全隐私保护抽奖应用
            </p>
          </div>

          {!account && (
            <div className="bg-white rounded-lg shadow-lg p-6 mb-8 text-center">
              <h2 className="text-2xl font-semibold mb-4">连接钱包开始抽奖</h2>
              <button
                onClick={connectWallet}
                className="bg-orange-600 hover:bg-orange-700 text-white font-bold py-3 px-6 rounded-lg transition duration-200"
              >
                连接MetaMask
              </button>
            </div>
          )}

          {account && (
            <div className="bg-white rounded-lg shadow-lg p-6 text-center">
              <h2 className="text-2xl font-semibold mb-4">抽奖信息</h2>
              <p className="mb-4">这是一个FHEVM机密抽奖系统演示项目</p>
              <p className="text-sm text-gray-600 mb-4">
                完整的交互式应用请查看GitHub仓库中的本地部署说明
              </p>
              <div className="space-y-2 text-left">
                <p><strong>技术栈:</strong> Solidity + FHEVM + Next.js + React</p>
                <p><strong>功能:</strong> 机密抽奖、加密号码、隐私保护</p>
                <p><strong>教程:</strong> 查看GitHub仓库中的TUTORIAL.md</p>
                <p><strong>钱包地址:</strong> {account}</p>
              </div>
            </div>
          )}

          {error && (
            <div className="bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded mt-4">
              {error}
            </div>
          )}

          <div className="bg-white rounded-lg shadow-lg p-6 mt-8">
            <h3 className="text-xl font-semibold mb-4">🎰 技术说明</h3>
            <div className="grid md:grid-cols-3 gap-4 text-sm">
              <div className="p-4 bg-orange-50 rounded-lg">
                <h4 className="font-semibold mb-2">1. 加密号码</h4>
                <p>你的抽奖号码在发送到区块链之前被完全加密</p>
              </div>
              <div className="p-4 bg-red-50 rounded-lg">
                <h4 className="font-semibold mb-2">2. 隐私比较</h4>
                <p>智能合约在加密状态下比较号码和中奖号码</p>
              </div>
              <div className="p-4 bg-pink-50 rounded-lg">
                <h4 className="font-semibold mb-2">3. 解密结果</h4>
                <p>只有最终的中奖结果被解密并公开</p>
              </div>
            </div>
          </div>

          <div className="bg-white rounded-lg shadow-lg p-6 mt-8">
            <h3 className="text-xl font-semibold mb-4">🎯 抽奖特色</h3>
            <div className="grid md:grid-cols-2 gap-6">
              <div className="p-4 bg-gradient-to-r from-orange-100 to-red-100 rounded-lg">
                <h4 className="font-semibold mb-2 text-orange-800">🔐 完全隐私</h4>
                <p className="text-sm text-orange-700">
                  所有抽奖号码都被加密保护，确保参与者隐私
                </p>
              </div>
              <div className="p-4 bg-gradient-to-r from-red-100 to-pink-100 rounded-lg">
                <h4 className="font-semibold mb-2 text-red-800">🎲 公平透明</h4>
                <p className="text-sm text-red-700">
                  中奖号码在区块链上生成，确保抽奖公平性
                </p>
              </div>
              <div className="p-4 bg-gradient-to-r from-pink-100 to-purple-100 rounded-lg">
                <h4 className="font-semibold mb-2 text-pink-800">⚡ 即时开奖</h4>
                <p className="text-sm text-pink-700">
                  抽奖结束后立即公布结果，无需等待
                </p>
              </div>
              <div className="p-4 bg-gradient-to-r from-purple-100 to-indigo-100 rounded-lg">
                <h4 className="font-semibold mb-2 text-purple-800">🏆 中奖统计</h4>
                <p className="text-sm text-purple-700">
                  实时统计中奖人数和总参与人数
                </p>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};

export default Home;
