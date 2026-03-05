import { PersistenceV2 } from '@kit.ArkUI';
import { relationalStore } from '@kit.ArkData';
import { UserMySQLDao, UserEntity, UserRegisterData, UpdateParams } from '../utils/UserMySQLDao';
import { LocalMySQLService } from '../utils/LocalMySQLService';

/**
 * 用户持久化数据 - 兼容旧代码
 */
@ObservedV2
class UserPersistenceData {
  @Trace isLogin: boolean = false;
  @Trace userName: string = '点击登录';
  @Trace userAvatar: string = '';
  @Trace phone: string = 'a00000000000';
  @Trace email: string = '';
  @Trace password: string = '';
}

/**
 * 用户信息管理类 - 集成本地MySQL
 */
@ObservedV2
export class UserInfo {
  private static _instance: UserInfo;

  // 持久化数据连接（向后兼容）
  private persistenceData: UserPersistenceData;
  
  // 当前MySQL用户数据
  @Trace private _currentMySQLUser: UserEntity | null = null;

  public static get instance() {
    if (!UserInfo._instance) {
      UserInfo._instance = new UserInfo();
    }
    return UserInfo._instance;
  }

  constructor() {
    // 初始化持久化数据（向后兼容）
    this.persistenceData = PersistenceV2.connect(UserPersistenceData, 'UserData', () => new UserPersistenceData())!;
    
    // 初始化MySQL连接
    this.initMySQLConnection();
  }

  /**
   * 初始化MySQL连接
   */
  private async initMySQLConnection(): Promise<void> {
    try {
      await LocalMySQLService.connect();
      console.log('🚀 本地MySQL数据库初始化成功');

      // 加载当前登录用户
      await this.loadCurrentMySQLUser();
    } catch (error) {
      console.error('❌ 本地MySQL数据库初始化失败:', error);
      // 如果MySQL失败，回退到PersistenceV2
      console.log('⚠️ 回退到本地持久化存储');
    }
  }

  

  /**
   * 加载当前MySQL登录用户
   */
  private async loadCurrentMySQLUser(): Promise<void> {
    try {
      const allUsers = await UserMySQLDao.findAll();
      let loggedInUser: UserEntity | null = null;
      
      for (let i = 0; i < allUsers.length; i++) {
        if (allUsers[i].isLogin) {
          loggedInUser = allUsers[i];
          break;
        }
      }
      
      if (loggedInUser !== null) {
        this._currentMySQLUser = loggedInUser;
        console.log('📥 已加载MySQL登录用户:', loggedInUser.username);
      }
    } catch (error) {
      console.error('❌ 加载MySQL用户失败:', error);
    }
  }

  // 向后兼容的属性访问器
  get isLogin(): boolean {
    return this._currentMySQLUser?.isLogin || this.persistenceData.isLogin;
  }
  
  // 移除isLogin setter中的异步操作
  set isLogin(value: boolean) {
    this.persistenceData.isLogin = value;
    if (this._currentMySQLUser !== null) {
      this._currentMySQLUser.isLogin = value;
      // 移除异步操作，避免UI卡顿
    }
  }

  get userName(): string {
    if (this._currentMySQLUser !== null) {
      return this._currentMySQLUser.username;
    }
    return this.persistenceData.userName;
  }
  
  set userName(value: string) {
    this.persistenceData.userName = value;
    if (this._currentMySQLUser !== null) {
      this._currentMySQLUser.username = value;
    }
  }

  get userAvatar(): ResourceStr {
    if (this._currentMySQLUser !== null && this._currentMySQLUser.userAvatar !== '') {
      return this._currentMySQLUser.userAvatar as ResourceStr;
    }
    return this.persistenceData.userAvatar ? this.persistenceData.userAvatar as ResourceStr : $r('app.media.avatar');
  }
  
  set userAvatar(value: ResourceStr) {
    this.persistenceData.userAvatar = value.toString();
    if (this._currentMySQLUser !== null) {
      this._currentMySQLUser.userAvatar = value.toString();
    }
  }

  get phone(): string {
    return this._currentMySQLUser?.phone || this.persistenceData.phone;
  }
  
  set phone(value: string) {
    this.persistenceData.phone = value;
    if (this._currentMySQLUser !== null) {
      this._currentMySQLUser.phone = value;
    }
  }

  get email(): string {
    return this._currentMySQLUser?.email || this.persistenceData.email;
  }
  
  set email(value: string) {
    this.persistenceData.email = value;
    if (this._currentMySQLUser !== null) {
      this._currentMySQLUser.email = value;
    }
  }

  get password(): string {
    return this._currentMySQLUser?.password || this.persistenceData.password;
  }
  
  set password(value: string) {
    this.persistenceData.password = value;
    if (this._currentMySQLUser !== null) {
      this._currentMySQLUser.password = value;
    }
  }

  // MySQL风格的用户注册
  async register(userName: string, email: string, phone: string, password: string): Promise<boolean> {
    try {
      console.log('📝 MySQL用户注册:', { userName, email, phone });
      
      // 检查用户是否已存在
      const existingUser = await UserMySQLDao.findByPhone(phone);
      if (existingUser !== null) {
        console.log('⚠️ 用户已存在，更新信息');
        const updateData = new UpdateParams()
          .setUsername(userName)
          .setEmail(email)
          .setPassword(password)
          .setUserAvatar($r('app.media.avatar').toString())
          .setIsLogin(true);
        await UserMySQLDao.update(phone, updateData);
      } else {
        // 注册新用户
        const userData = new UserRegisterData(
          userName,
          email,
          phone,
          password,
          $r('app.media.avatar').toString(),
          true,
          Date.now(),
          Date.now()
        );
        await UserMySQLDao.register(userData);
      }

      // 更新当前用户
      this._currentMySQLUser = await UserMySQLDao.findByPhone(phone);
      
      // 同步到持久化数据
      this.persistenceData.userName = userName;
      this.persistenceData.email = email;
      this.persistenceData.phone = phone;
      this.persistenceData.password = password;
      this.persistenceData.isLogin = true;
      
      console.log('✅ MySQL用户注册成功');
      return true;
      
    } catch (error) {
      console.error('❌ MySQL用户注册失败:', error);
      
      // 回退到持久化存储
      console.log('⚠️ 回退到持久化存储注册');
      this.persistenceData.userName = userName;
      this.persistenceData.email = email;
      this.persistenceData.phone = phone;
      this.persistenceData.password = password;
      this.persistenceData.isLogin = true;
      
      return false;
    }
  }

  // MySQL风格的用户登录
  async login(phone: string, password: string): Promise<boolean> {
    try {
      console.log('🔐 MySQL用户登录:', phone);
      
      const user = await UserMySQLDao.login(phone, password);
      if (user !== null) {
        this._currentMySQLUser = user;
        
        // 同步到持久化数据
        this.persistenceData.userName = user.username;
        this.persistenceData.email = user.email;
        this.persistenceData.phone = user.phone;
        this.persistenceData.password = user.password;
        this.persistenceData.isLogin = true;
        
        console.log('✅ MySQL用户登录成功');
        return true;
      } else {
        console.log('❌ MySQL用户登录失败：用户名或密码错误');
        return false;
      }
      
    } catch (error) {
      console.error('❌ MySQL登录异常:', error);
      
      // 回退到持久化存储验证
      console.log('⚠️ 回退到持久化存储登录验证');
      if (this.persistenceData.phone === phone && this.persistenceData.password === password) {
        this.persistenceData.isLogin = true;
        return true;
      }
      
      return false;
    }
  }

  logIn(){
    this.isLogin = true;
    this.userName = '华为用户';
  }

  huaweiLogin(){
    this.isLogin = true;
    this.userName = '华为用户';
  }

  // 同步的退出方法
  logOut(){
    this.isLogin = false;
    // 强制重置用户名
    this.persistenceData.userName = '点击登录';
    this._currentMySQLUser = null;
  }

  // 异步的退出方法（可选，用于后台更新数据库）
  async logout(): Promise<void> {
    this.logOut(); // 先同步退出
    
    // 异步更新MySQL状态
    if (this._currentMySQLUser !== null) {
      try {
        await UserMySQLDao.updateLoginStatus(this._currentMySQLUser.phone, false);
        console.log('MySQL登出状态更新成功');
      } catch (error) {
        console.error('MySQL登出状态更新失败:', error);
      }
    }
  }

  /**
   * 调试方法：查看MySQL中的所有用户
   */
  async debugShowMySQLUsers(): Promise<void> {
    try {
      const users = await UserMySQLDao.findAll();
      console.log('🗃️ MySQL数据库用户列表:');
      for (let i = 0; i < users.length; i++) {
        const user = users[i];
        console.log(`${i + 1}. ${user.username} (${user.phone}) - ${user.isLogin ? '已登录' : '未登录'}`);
      }
    } catch (error) {
      console.error('❌ 获取MySQL用户列表失败:', error);
    }
  }

  /**
   * 重置所有用户的登录状态
   */
  async resetAllUserLoginStatus(): Promise<void> {
    try {
      await UserMySQLDao.resetAllLoginStatus();
      this._currentMySQLUser = null;
      console.log('✅ 已重置所有用户的登录状态');
    } catch (error) {
      console.error('重置登录状态失败:', error);
    }
  }
}