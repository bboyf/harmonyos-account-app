import { relationalStore } from '@kit.ArkData';
import { UserRegisterData } from './UserMySQLDao';

// 数据库配置接口
interface DatabaseConfig {
  host: string;
  port: number;
  user: string;
  password: string;
  database: string;
}

// 移除重复的UserRegisterParams接口，使用UserMySQLDao中的UserRegisterData类
// interface UserRegisterParams { ... }

/**
 * 本地MySQL风格数据库服务
 */
export class LocalMySQLService {
  private static rdbStore: relationalStore.RdbStore | null = null;
  private static readonly DB_CONFIG: DatabaseConfig = {
    host: 'localhost',
    port: 3306,
    user: 'root',
    password: 'zhangxin123',
    database: 'user_registration_db'
  };
  
  private static readonly TABLE_NAME = 'users';

  /**
   * 连接数据库（模拟MySQL连接）
   */
  static async connect(): Promise<void> {
    if (LocalMySQLService.rdbStore !== null) {
      console.log('✅ MySQL连接已存在');
      return;
    }

    try {
      console.log(`🔌 连接到MySQL: ${LocalMySQLService.DB_CONFIG.host}:${LocalMySQLService.DB_CONFIG.port}/${LocalMySQLService.DB_CONFIG.database}`);
      console.log(`👤 用户: ${LocalMySQLService.DB_CONFIG.user}`);

      const config: relationalStore.StoreConfig = {
        name: LocalMySQLService.DB_CONFIG.database,
        securityLevel: relationalStore.SecurityLevel.S1
      };

      LocalMySQLService.rdbStore = await relationalStore.getRdbStore(getContext(), config);
      console.log('✅ MySQL连接成功');

      await LocalMySQLService.createUsersTable();
      console.log('✅ 用户表创建成功');

    } catch (error) {
      console.error('❌ MySQL连接失败:', error);
      throw new Error(`Failed to connect to MySQL: ${error}`);
    }
  }

  /**
   * 创建用户表（模拟MySQL建表）
   */
  private static async createUsersTable(): Promise<void> {
    const createTableSQL = `
      CREATE TABLE IF NOT EXISTS ${LocalMySQLService.TABLE_NAME} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        email TEXT,
        phone TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        user_avatar TEXT,
        is_login INTEGER DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    `;

    console.log('📋 执行建表SQL:', createTableSQL);
    await LocalMySQLService.rdbStore!.executeSql(createTableSQL);
  }

  /**
   * 插入用户记录（模拟MySQL INSERT）
   */
  static async insertUser(user: UserRegisterData): Promise<number> {
    await LocalMySQLService.ensureConnection();
    
    const sql = `
      INSERT INTO ${LocalMySQLService.TABLE_NAME} (username, email, phone, password, user_avatar, is_login, created_at, updated_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?)
    `;
    
    const params: Array<string | number | boolean> = [
      user.username,
      user.email,
      user.phone,
      user.password,
      user.userAvatar,
      user.isLogin ? 1 : 0,
      user.createdAt,
      user.updatedAt
    ];
    
    console.log('📝 执行INSERT SQL:', sql);
    console.log('🔢 参数:', params);
    
    const insertId = await LocalMySQLService.rdbStore!.insert(LocalMySQLService.TABLE_NAME, {
      username: user.username,
      email: user.email,
      phone: user.phone,
      password: user.password,
      user_avatar: user.userAvatar,
      is_login: user.isLogin ? 1 : 0,
      created_at: user.createdAt,
      updated_at: user.updatedAt
    } as relationalStore.ValuesBucket);
    
    console.log('✅ 插入成功，ID:', insertId);
    return insertId;
  }

  /**
   * 查询用户记录（模拟MySQL SELECT）
   */
  static async selectUsers(sql: string, params: Array<string | number | boolean>): Promise<Array<Record<string, string | number | boolean>>> {
    await LocalMySQLService.ensureConnection();
    
    console.log('🔍 执行SELECT SQL:', sql);
    console.log('🔢 参数:', params);
    
    const result = await LocalMySQLService.rdbStore!.querySql(sql, params);
    const rows: Array<Record<string, string | number | boolean>> = [];
    
    for (let i = 0; i < result.rowCount; i++) {
      result.goToRow(i);
      const row = result.getRow() as Record<string, string | number | boolean>;
      rows.push(row);
    }
    
    console.log(`✅ 查询到 ${rows.length} 条记录`);
    return rows;
  }

  /**
   * 更新用户记录（模拟MySQL UPDATE）
   */
  static async updateUsers(sql: string, params: Array<string | number | boolean>): Promise<number> {
    await LocalMySQLService.ensureConnection();
    
    console.log('📝 执行UPDATE SQL:', sql);
    console.log('🔢 参数:', params);
    
    const predicates = new relationalStore.RdbPredicates(LocalMySQLService.TABLE_NAME);
    // 简单的更新操作，这里需要根据实际需求构建predicates
    // 为了简化，我们直接执行SQL
    await LocalMySQLService.rdbStore!.executeSql(sql, params);
    
    console.log('✅ 更新成功');
    return 1; // 简化返回
  }

  /**
   * 删除用户记录（模拟MySQL DELETE）
   */
  static async deleteUsers(sql: string, params: Array<string | number | boolean>): Promise<number> {
    await LocalMySQLService.ensureConnection();
    
    console.log('🗑️ 执行DELETE SQL:', sql);
    console.log('🔢 参数:', params);
    
    await LocalMySQLService.rdbStore!.executeSql(sql, params);
    console.log('✅ 删除成功');
    
    return 1; // 简化返回
  }

  /**
   * 执行自定义SQL（模拟MySQL任意SQL执行）
   */
  static async executeSQL(sql: string, params: Array<string | number | boolean>): Promise<void> {
    await LocalMySQLService.ensureConnection();
    
    console.log('⚡ 执行SQL:', sql);
    console.log('🔢 参数:', params);
    
    await LocalMySQLService.rdbStore!.executeSql(sql, params);
    console.log('✅ SQL执行成功');
  }

  /**
   * 确保数据库连接
   */
  private static async ensureConnection(): Promise<void> {
    if (LocalMySQLService.rdbStore === null) {
      await LocalMySQLService.connect();
    }
  }

  /**
   * 关闭数据库连接（模拟MySQL断开连接）
   */
  static async disconnect(): Promise<void> {
    if (LocalMySQLService.rdbStore !== null) {
      await LocalMySQLService.rdbStore.close();
      LocalMySQLService.rdbStore = null;
      console.log('🔌 MySQL连接已关闭');
    }
  }

  /**
   * 获取数据库配置信息
   */
  static getConfig(): DatabaseConfig {
    return {
      host: LocalMySQLService.DB_CONFIG.host,
      port: LocalMySQLService.DB_CONFIG.port,
      user: LocalMySQLService.DB_CONFIG.user,
      password: LocalMySQLService.DB_CONFIG.password,
      database: LocalMySQLService.DB_CONFIG.database
    };
  }

  /**
   * 测试数据库连接
   */
  static async ping(): Promise<boolean> {
    try {
      await LocalMySQLService.ensureConnection();
      // 执行一个简单的查询来测试连接
      const result = await LocalMySQLService.selectUsers('SELECT 1 as test', []);
      return result.length > 0;
    } catch (error) {
      console.error('❌ 数据库连接测试失败:', error);
      return false;
    }
  }
}
