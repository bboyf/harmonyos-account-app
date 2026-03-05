import { LocalMySQLService } from './LocalMySQLService';

// 用户实体类
export class UserEntity {
  id?: number;
  username: string;
  email: string;
  phone: string;
  password: string;
  userAvatar: string;
  isLogin: boolean;
  createdAt: number;
  updatedAt: number;

  constructor(
    username: string,
    email: string,
    phone: string,
    password: string,
    userAvatar: string,
    isLogin: boolean,
    createdAt: number,
    updatedAt: number,
    id?: number
  ) {
    this.username = username;
    this.email = email;
    this.phone = phone;
    this.password = password;
    this.userAvatar = userAvatar;
    this.isLogin = isLogin;
    this.createdAt = createdAt;
    this.updatedAt = updatedAt;
    if (id !== undefined) {
      this.id = id;
    }
  }
}

// 用户注册数据类
export class UserRegisterData {
  username: string;
  email: string;
  phone: string;
  password: string;
  userAvatar: string;
  isLogin: boolean;
  createdAt: number;
  updatedAt: number;

  constructor(
    username: string,
    email: string,
    phone: string,
    password: string,
    userAvatar: string,
    isLogin: boolean,
    createdAt: number,
    updatedAt: number
  ) {
    this.username = username;
    this.email = email;
    this.phone = phone;
    this.password = password;
    this.userAvatar = userAvatar;
    this.isLogin = isLogin;
    this.createdAt = createdAt;
    this.updatedAt = updatedAt;
  }
}

// 更新参数类
export class UpdateParams {
  username?: string;
  email?: string;
  password?: string;
  userAvatar?: string;
  isLogin?: boolean;

  constructor() {
    // 默认构造函数
  }

  setUsername(username: string): UpdateParams {
    this.username = username;
    return this;
  }

  setEmail(email: string): UpdateParams {
    this.email = email;
    return this;
  }

  setPassword(password: string): UpdateParams {
    this.password = password;
    return this;
  }

  setUserAvatar(userAvatar: string): UpdateParams {
    this.userAvatar = userAvatar;
    return this;
  }

  setIsLogin(isLogin: boolean): UpdateParams {
    this.isLogin = isLogin;
    return this;
  }
}

/**
 * 用户数据访问对象 - 模拟MySQL的DAO模式
 */
export class UserMySQLDao {
  
  /**
   * 注册新用户
   */
  static async register(userData: UserRegisterData): Promise<number> {
    console.log('👤 用户注册:', userData.username, userData.email, userData.phone);
    return await LocalMySQLService.insertUser(userData);
  }

  /**
   * 根据手机号查找用户
   */
  static async findByPhone(phone: string): Promise<UserEntity | null> {
    const sql = 'SELECT * FROM users WHERE phone = ?';
    const params: Array<string | number | boolean> = [phone];
    const rows = await LocalMySQLService.selectUsers(sql, params);
    
    if (rows.length > 0) {
      const row = rows[0];
      return new UserEntity(
        row.username as string,
        row.email as string,
        row.phone as string,
        row.password as string,
        row.user_avatar as string,
        (row.is_login as number) === 1,
        row.created_at as number,
        row.updated_at as number,
        row.id as number
      );
    }
    
    return null;
  }

  /**
   * 用户登录验证
   */
  static async login(phone: string, password: string): Promise<UserEntity | null> {
    const sql = 'SELECT * FROM users WHERE phone = ? AND password = ?';
    const params: Array<string | number | boolean> = [phone, password];
    const rows = await LocalMySQLService.selectUsers(sql, params);
    
    if (rows.length > 0) {
      const row = rows[0];
      
      // 更新登录状态
      await UserMySQLDao.updateLoginStatus(phone, true);
      
      return new UserEntity(
        row.username as string,
        row.email as string,
        row.phone as string,
        row.password as string,
        row.user_avatar as string,
        true, // 登录状态设为true
        row.created_at as number,
        row.updated_at as number,
        row.id as number
      );
    }
    
    return null;
  }

  /**
   * 更新用户登录状态
   */
  static async updateLoginStatus(phone: string, isLogin: boolean): Promise<void> {
    const sql = 'UPDATE users SET is_login = ?, updated_at = ? WHERE phone = ?';
    const params: Array<string | number | boolean> = [isLogin ? 1 : 0, Date.now(), phone];
    
    await LocalMySQLService.executeSQL(sql, params);
  }

  /**
   * 获取所有用户
   */
  static async findAll(): Promise<UserEntity[]> {
    const sql = 'SELECT * FROM users ORDER BY created_at DESC';
    const rows = await LocalMySQLService.selectUsers(sql, []);
    
    const users: UserEntity[] = [];
    for (let i = 0; i < rows.length; i++) {
      const row = rows[i];
      users.push(new UserEntity(
        row.username as string,
        row.email as string,
        row.phone as string,
        row.password as string,
        row.user_avatar as string,
        (row.is_login as number) === 1,
        row.created_at as number,
        row.updated_at as number,
        row.id as number
      ));
    }
    
    return users;
  }

  /**
   * 更新用户信息
   */
  static async update(phone: string, updates: UpdateParams): Promise<void> {
    const setParts: string[] = [];
    const params: Array<string | number | boolean> = [];
    
    if (updates.username !== undefined) {
      setParts.push('username = ?');
      params.push(updates.username);
    }
    if (updates.email !== undefined) {
      setParts.push('email = ?');
      params.push(updates.email);
    }
    if (updates.password !== undefined) {
      setParts.push('password = ?');
      params.push(updates.password);
    }
    if (updates.userAvatar !== undefined) {
      setParts.push('user_avatar = ?');
      params.push(updates.userAvatar);
    }
    if (updates.isLogin !== undefined) {
      setParts.push('is_login = ?');
      params.push(updates.isLogin ? 1 : 0);
    }
    
    if (setParts.length > 0) {
      setParts.push('updated_at = ?');
      params.push(Date.now());
      
      const sql = `UPDATE users SET ${setParts.join(', ')} WHERE phone = ?`;
      params.push(phone);
      
      await LocalMySQLService.executeSQL(sql, params);
    }
  }

  /**
   * 删除用户
   */
  static async delete(phone: string): Promise<void> {
    const sql = 'DELETE FROM users WHERE phone = ?';
    const params: Array<string | number | boolean> = [phone];
    await LocalMySQLService.executeSQL(sql, params);
  }

  /**
   * 重置所有用户的登录状态
   */
  static async resetAllLoginStatus(): Promise<void> {
    const sql = 'UPDATE users SET is_login = 0, updated_at = ?';
    const params: Array<string | number | boolean> = [Date.now()];
    
    await LocalMySQLService.executeSQL(sql, params);
    console.log('✅ 已重置所有用户的登录状态');
  }
}
