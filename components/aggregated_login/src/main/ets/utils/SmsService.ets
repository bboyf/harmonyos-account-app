// SmsService.ets - 模拟短信服务
// import { http } from '@kit.NetworkKit'; // 模拟模式不需要HTTP请求

// 定义接口类型
interface VerifyCodeRecord {
  code: string;
  expireTime: number;
}

// 模拟模式不需要这些接口
// interface ClHeaders {
//   'Content-Type': string;
//   'Accept': string;
//   'Authorization': string;
// }
//
// interface ClRequestBody {
//   to: string;
//   appId: string;
//   templateId: string;
//   datas: string[];
// }
//
// interface ClResponse {
//   statusCode: string;
//   statusMsg?: string;
//   smsMessageSid?: string;
//   smsStatus?: string;
// }

export class SmsService {
  // 模拟模式配置
  private static readonly SIMULATION_MODE = true;

  // 验证码存储
  private static verifyCodes: Record<string, VerifyCodeRecord> = {};

  // 生成6位数字验证码
  static generateVerifyCode(): string {
    return Math.floor(100000 + Math.random() * 900000).toString();
  }

  // 发送短信验证码 - 模拟模式
  static async sendVerifyCode(phoneNumber: string): Promise<boolean> {
    try {
      console.log('=== 模拟短信服务发送验证码 ===');
      console.log('手机号:', phoneNumber);

      // 验证手机号格式
      if (!/^\d{11}$/.test(phoneNumber)) {
        console.error('❌ 手机号格式不正确');
        return false;
      }

      // 生成验证码
      const verifyCode = SmsService.generateVerifyCode();
      console.log('📱 模拟发送验证码:', verifyCode);

      // 模拟网络延迟
      await new Promise<void>((resolve) => setTimeout(resolve, 1000));

      // 模拟发送成功
      console.log('✅ 模拟短信发送成功!');
      console.log(`📨 验证码已发送到: ${phoneNumber}`);
      console.log(`🔢 验证码: ${verifyCode} (有效期5分钟)`);

      // 保存验证码
      SmsService.saveVerifyCode(phoneNumber, verifyCode);
      console.log(`💾 验证码已保存: ${phoneNumber} -> ${verifyCode}`);

      // 在控制台显示验证码（便于调试）
      console.log('🔍 调试信息: 验证码已生成并保存，可在控制台查看');

      return true;
    } catch (error) {
      console.error('❌ 模拟发送短信异常:', error);
      return false;
    }
  }

  // 模拟模式不需要签名和加密方法

  // 验证短信验证码
  static verifyCode(phoneNumber: string, inputCode: string): boolean {
    const stored = SmsService.verifyCodes[phoneNumber];
    
    if (!stored) {
      console.log('❌ 验证码不存在');
      return false;
    }
    
    if (Date.now() > stored.expireTime) {
      console.log('❌ 验证码已过期');
      SmsService.removeVerifyCode(phoneNumber);
      return false;
    }
    
    const isValid = stored.code === inputCode;
    if (isValid) {
      console.log('✅ 验证码验证成功');
      SmsService.removeVerifyCode(phoneNumber);
    } else {
      console.log('❌ 验证码错误');
    }
    
    return isValid;
  }

  // 保存验证码
  private static saveVerifyCode(phoneNumber: string, code: string): void {
    SmsService.verifyCodes[phoneNumber] = {
      code: code,
      expireTime: Date.now() + 5 * 60 * 1000 // 5分钟过期
    };
    console.log(`💾 验证码已保存: ${phoneNumber} -> ${code}`);
  }

  // 删除验证码（替代delete操作符）
  private static removeVerifyCode(phoneNumber: string): void {
    const newVerifyCodes: Record<string, VerifyCodeRecord> = {};
    const keys = Object.keys(SmsService.verifyCodes);
    
    for (let i = 0; i < keys.length; i++) {
      const key = keys[i];
      if (key !== phoneNumber) {
        newVerifyCodes[key] = SmsService.verifyCodes[key];
      }
    }
    
    SmsService.verifyCodes = newVerifyCodes;
  }

  // 清理过期验证码
  static cleanExpiredCodes(): void {
    const now = Date.now();
    const keysToDelete: string[] = [];
    
    const keys = Object.keys(SmsService.verifyCodes);
    for (let i = 0; i < keys.length; i++) {
      const phone = keys[i];
      if (SmsService.verifyCodes[phone].expireTime < now) {
        keysToDelete.push(phone);
      }
    }
    
    for (let i = 0; i < keysToDelete.length; i++) {
      SmsService.removeVerifyCode(keysToDelete[i]);
    }
    
    if (keysToDelete.length > 0) {
      console.log(`🧹 清理了 ${keysToDelete.length} 个过期验证码`);
    }
  }

  // 模拟模式不需要签名测试
}