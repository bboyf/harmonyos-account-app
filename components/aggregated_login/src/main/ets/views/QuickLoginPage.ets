import { hilog } from '@kit.PerformanceAnalysisKit';
import { authentication, loginComponentManager, LoginWithHuaweiIDButton } from '@kit.AccountKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { connection } from '@kit.NetworkKit';
import { common } from '@kit.AbilityKit';
import { readDataFromRawFile } from '@ohos_agcit/daily_schedule_utils';
import { dealAllError,ErrorCode } from '../common/LoginConstants';
import { AppStorageV2, promptAction } from '@kit.ArkUI';
import { JSON } from '@kit.ArkTS';
import { UserInfo } from '../model/UserInfo';
// import {  MainEntryVM } from '@ohos_agcit/daily_schedule_common_lib';
import { MainEntryVM } from 'E:\\First-year_graduate_courses\\HarmonyOS\\code\\homework_end\\products\\entry\\src\\main\\ets\\viewmodels\\MainEntryVM.ets';
import { AvoidArea } from '@ohos_agcit/daily_schedule_component_lib';
import { NavParam, PrivacyContent } from '../model/Index';
import { UserMySQLDao } from '../utils/UserMySQLDao';


@Builder
export function QuickLoginPageBuilder() {
  QuickLoginPage();
}

@ComponentV2
export struct QuickLoginPage {
  vm: MainEntryVM = MainEntryVM.instance;
  logTag: string = 'QuickLoginPage';
  domainId: number = 0x0000;
  privacyText: loginComponentManager.PrivacyText[] = [
    {
      text: '已阅读并同意',
      type: loginComponentManager.TextType.PLAIN_TEXT,
    },
    {
      text: '《用户协议》',
      type: loginComponentManager.TextType.RICH_TEXT,
      tag: '',
    }, {
    text: '《隐私政策》',
    type: loginComponentManager.TextType.RICH_TEXT,
    tag: '',
  }, {
    text: '和',
    type: loginComponentManager.TextType.PLAIN_TEXT,
  }, {
    text: '《华为账号用户认证协议》',
    type: loginComponentManager.TextType.RICH_TEXT,
    tag: this.getProtocolUrl(),
  }, {
    text: '。',
    type: loginComponentManager.TextType.PLAIN_TEXT,
  }];
  controller: loginComponentManager.LoginWithHuaweiIDButtonController =
    new loginComponentManager.LoginWithHuaweiIDButtonController()
      .setAgreementStatus(loginComponentManager.AgreementStatus.NOT_ACCEPTED)
      .onClickLoginWithHuaweiIDButton((error: BusinessError, response: loginComponentManager.HuaweiIDCredential) => {
        if (error) {
          if (this.isSelected) {
            // mock登录
            this.userInfo.logIn();
            this.userInfo.phone = this.quickLoginAnonymousPhone;
            this.vm.navStack.pop();
          } else {
            this.showPopUp = true;
          }
        } else{
          this.handleLoginWithHuaweiIDButton(error, response);
          if (error) {
            dealAllError(error);
          }
        }
      });
  @Local quickLoginAnonymousPhone: string = '';
  @Local avoidArea: AvoidArea = AppStorageV2.connect(AvoidArea, () => new AvoidArea(0, 0))!;
  @Local isSelected: boolean = false;
  @Local showPopUp: boolean = false;
  @Local enableStatus: boolean = true;
  @Consumer('appPathStack') appPathStack: NavPathStack = new NavPathStack();
  private userInfo: UserInfo = UserInfo.instance;

  // 注册相关状态
  @Local isRegisterMode: boolean = false; // 是否为注册模式
  @Local registerUserName: string = '';
  @Local registerEmail: string = '';
  @Local registerPhone: string = '';
  @Local registerPassword: string = '';
  @Local registerConfirmPassword: string = '';
  @Local agreeToRegisterTerms: boolean = false;

  // 验证错误信息
  @Local userNameError: string = '';
  @Local emailError: string = '';
  @Local phoneError: string = '';
  @Local passwordError: string = '';
  @Local confirmPasswordError: string = '';

  // 跳转到其他登录方式页面
  jumpToOtherLogin() {
    const params: NavParam = {
      isSheet: false,
      icon: $r('app.media.app_icon'),
      themeColor: '#FFAA00',
      privacyContent: this.getPrivacyContent(),
      loginTypes: this.getLoginTypes(),
      isPersistence: false
    };
    this.vm.navStack.pushPathByName('OtherLoginPage', params);
  }

  // 获取隐私协议内容
  getPrivacyContent(): PrivacyContent[] {
    return [
      {
        privacyLabel: '《用户协议》',
        privacyUrl: this.getUserAgreementUrl(),
        privacyTag: '用户协议'
      }, {
      privacyLabel: '《隐私政策》',
      privacyUrl: this.getPrivacyPolicyUrl(),
      privacyTag: '隐私政策'
    }, {
      privacyLabel: '《华为账号用户认证协议》',
      privacyUrl: this.getProtocolUrl(),
      privacyTag: '华为账号用户认证协议'
    }
    ] as PrivacyContent[];
  }

  // 获取支持的登录方式
  getLoginTypes() {
    // 这里可以根据需要配置支持的第三方登录方式
    return [
    // 可以添加微信、QQ等登录方式
    // new Channel(LoginType.WECHAT, '微信', { appId: 'your_app_id' }, $r('app.media.wx_count'))
    ];
  }

  // 获取用户协议URL
  getUserAgreementUrl(): string {
    let userAgreementUrl = readDataFromRawFile<string>('data.json', 'user_agreement_url');
    return userAgreementUrl ? userAgreementUrl : '';
  }

  // 获取隐私政策URL
  getPrivacyPolicyUrl(): string {
    let privacyPolicyUrl = readDataFromRawFile<string>('data.json', 'privacy_policy_url');
    return privacyPolicyUrl ? privacyPolicyUrl : '';
  }

  handleLoginWithHuaweiIDButton(error: BusinessError | undefined, response: loginComponentManager.HuaweiIDCredential) {
    this.enableStatus = false;
    if (error) {
      hilog.error(this.domainId, this.logTag,
        `Failed to login with LoginWithHuaweiIDButton. errCode is ${error.code}, errMessage is ${error.message}`);
      if (error.code === ErrorCode.ERROR_CODE_AGREEMENT_STATUS_NOT_ACCEPTED) {
        this.showPopUp = true;
      } else {
        this.getUIContext().getPromptAction().showToast({
          message: JSON.stringify(error)
        })
      }
      this.enableStatus = true;
      return;
    }
    try {
      if (this.isSelected) {
        if (response) {
          hilog.info(this.domainId, this.logTag, 'Succeeded in clicking LoginWithHuaweiIDButton.');
          const authCode = response.authorizationCode;
          const openID = response.openID;
          const unionID = response.unionID;
          const idToken = response.idToken;
          // todo 待实现
          this.userInfo.logIn();
          this.userInfo.phone = this.quickLoginAnonymousPhone === '' ? this.userInfo.phone : this.quickLoginAnonymousPhone;
          this.vm.navStack.pop();
        }
      } else {
        this.showPopUp = true;
      }
    } catch (error) {
      hilog.error(this.domainId, this.logTag,
        `Failed to login with LoginWithHuaweiIDButton. errCode is ${error.code}, errMessage is ${error.message}`);
      promptAction.showToast({
        message: JSON.stringify(error)
      })
    } finally {
      this.enableStatus = true;
    }
  }

  jumpToPrivacyWebView(privacyText: loginComponentManager.PrivacyText) {
    const hasNet: boolean = connection.hasDefaultNetSync();
    if (!hasNet) {
      this.getUIContext().getPromptAction().showToast({
        message: '网络未连接，请检查网络设置'
      })
      return;
    }
    if (privacyText.tag && privacyText.tag !== '') {
      const systemLanguage: string = (getContext() as common.UIExtensionContext).config.language ?? '';
      hilog.info(this.domainId, this.logTag, `systemLanguage is ${systemLanguage}`);
      const params: Record<string, Object> = { 'protocolUrl': privacyText.tag + systemLanguage };
      this.vm.navStack?.pushPathByName('PrivacyAgreement', params);
    }
  }

  getProtocolUrl(): string {
    let privacyUrl = readDataFromRawFile<string>('data.json', 'privacy_url');
    return privacyUrl ? privacyUrl : '';
  }

  // 切换到注册模式
  switchToRegister() {
    this.isRegisterMode = true;
    this.clearRegisterForm();
  }

  // 切换到登录模式
  switchToLogin() {
    this.isRegisterMode = false;
    this.clearRegisterForm();
  }

  // 清空注册表单
  clearRegisterForm() {
    this.registerUserName = '';
    this.registerEmail = '';
    this.registerPhone = '';
    this.registerPassword = '';
    this.registerConfirmPassword = '';
    this.agreeToRegisterTerms = false;
    this.userNameError = '';
    this.emailError = '';
    this.phoneError = '';
    this.passwordError = '';
    this.confirmPasswordError = '';
  }

  // 表单验证
  validateRegisterForm(): boolean {
    let isValid = true;

    // 用户名验证
    if (this.registerUserName.length < 2) {
      this.userNameError = '用户名至少2个字符';
      isValid = false;
    } else {
      this.userNameError = '';
    }

    // 邮箱验证
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailRegex.test(this.registerEmail)) {
      this.emailError = '请输入有效的邮箱地址';
      isValid = false;
    } else {
      this.emailError = '';
    }

    // 手机号验证
    const phoneRegex = /^1[3-9]\d{9}$/;
    if (!phoneRegex.test(this.registerPhone)) {
      this.phoneError = '请输入有效的手机号';
      isValid = false;
    } else {
      this.phoneError = '';
    }

    // 密码验证
    if (this.registerPassword.length < 6) {
      this.passwordError = '密码至少6个字符';
      isValid = false;
    } else {
      this.passwordError = '';
    }

    // 确认密码验证
    if (this.registerPassword !== this.registerConfirmPassword) {
      this.confirmPasswordError = '两次输入的密码不一致';
      isValid = false;
    } else {
      this.confirmPasswordError = '';
    }

    return isValid;
  }

    // 处理注册
  handleRegister() {
    if (!this.agreeToRegisterTerms) {
      promptAction.showToast({
        message: '请先同意用户协议和隐私政策'
      });
      return;
    }

    if (!this.validateRegisterForm()) {
      return;
    }

    // 模拟注册成功
   this.userInfo.register(this.registerUserName, this.registerEmail, this.registerPhone, this.registerPassword);

    promptAction.showToast({
      message: '注册成功！请使用账号密码登录'
    });

    // 切换回登录模式，清空注册表单
    this.switchToLogin();

  }

    build() {
    NavDestination() {
      Scroll() {
        Column() {
          // 标题栏
          Row() {
            Text(this.isRegisterMode ? '用户注册' : '登录')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .width('100%')
              .textAlign(TextAlign.Center);
          }
          .width('100%')
          .padding({ top: 20, bottom: 16 })

          // 根据模式显示不同的内容
          if (this.isRegisterMode) {
            this.buildRegisterContent()
          } else {
            this.buildLoginContent()
          }

          // 添加底部空白，确保内容可以完全滚动
          Blank()
            .height(100)
        }
        .width('100%')
        .padding({
          left: '4%',
          right: '4%',
          top: px2vp(this.avoidArea.topRectHeight)
        })
      }
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
      .height('100%')
    }
    .backgroundColor($r('sys.color.background_secondary'))
    .onReady((cxt: NavDestinationContext) => {
      if (!this.isRegisterMode) {
        this.obtainAnonymousPhone();
      }
    })
    .onBackPressed(() => {
      this.vm.navStack.pop();
      return true;
    })
    .hideTitleBar(false);
  }

  @Builder
  buildLoginContent() {
    Column() {
      // 华为账号信息显示
      Column() {
        Row() {
          Image($r('app.media.app_icon'))
            .width(100)
            .aspectRatio(1)
            .draggable(false)
            .copyOption(CopyOptions.None)
            .borderRadius(20)
            .onComplete(() => {
              hilog.info(this.domainId, this.logTag, 'Succeeded in loading appIcon.');
            })
            .padding({
              top: 10,
            })
            .onError(() => {
              hilog.error(this.domainId, this.logTag, 'Failed to load appIcon.');
            });
        }
        .padding({
          top: 60,
        });

        Column() {
          Text(this.quickLoginAnonymousPhone)
            .fontSize(36)
            .fontColor($r('sys.color.ohos_id_color_text_primary'))
            .fontFamily($r('sys.string.ohos_id_text_font_family_medium'))
            .fontWeight(FontWeight.Bold)
            .lineHeight(48)
            .height(48)
            .textAlign(TextAlign.Center)
            .maxLines(1)
            .constraintSize({ maxWidth: '100%', minHeight: 48 });

          Text('华为账号绑定号码')
            .fontSize($r('sys.float.Body_S'))
            .fontColor($r('sys.color.ohos_id_color_text_secondary'))
            .fontFamily($r('sys.string.ohos_id_text_font_family_regular'))
            .fontWeight(FontWeight.Regular)
            .lineHeight(16)
            .height(16)
            .textAlign(TextAlign.Center)
            .maxLines(1)
            .constraintSize({ maxWidth: '100%' })
            .margin({ top: 8 });
        }
        .margin({ top: 30 })
      }
      .height('30%')
      .align(Alignment.Bottom)
      .width('100%');

      Column() {
        // 华为账号一键登录按钮
        Column() {
          LoginWithHuaweiIDButton({
            params: {
              style: loginComponentManager.Style.BUTTON_CUSTOM,
              customButtonParams: {backgroundColor: '#FFAA00'},
              extraStyle: {
                buttonStyle: new loginComponentManager.ButtonStyle().loadingStyle({
                  show: true,
                })
              },
              loginType: loginComponentManager.LoginType.QUICK_LOGIN,
            },
            controller: this.controller,
          }).id('login_with_huaweiId_button')
        }
        .height(40)
        .width('100%')
        .margin({ top: 80 });

        // 其他方式登录按钮
        Button('其他方式登录')
          .width('100%')
          .height(40)
          .backgroundColor($r('sys.color.comp_background_tertiary'))
          .fontColor($r('sys.color.font_primary'))
          .fontSize($r('sys.float.Body_L'))
          .margin({ top: 20 })
          .onClick(() => {
            this.jumpToOtherLogin();
          });

        // 注册按钮
        Button('新用户注册')
          .width('100%')
          .height(40)
          .backgroundColor(Color.Transparent)
          .fontColor('#FFAA00')
          .fontSize($r('sys.float.Body_L'))
          .margin({ top: 10 })
          .onClick(() => {
            this.switchToRegister();
          });

        Blank()

        // 协议同意复选框
        Flex({
          justifyContent: FlexAlign.Center,
          alignItems: ItemAlign.Start,
        })
        {
          Row() {
            Checkbox({ name: 'privacyCheckbox', group: 'privacyCheckboxGroup' })
              .width(24)
              .height(24)
              .focusable(true)
              .focusOnTouch(true)
              .selectedColor($r('sys.color.comp_background_emphasize'))
              .select(this.isSelected)
              .enabled(this.enableStatus)
              .margin({ top: 0 })
              .onChange((value: boolean) => {
                hilog.info(this.domainId, this.logTag, `agreementChecked: ${value}`);
                if (value) {
                  this.isSelected = true;
                  this.showPopUp = false;
                  this.controller.setAgreementStatus(loginComponentManager.AgreementStatus.ACCEPTED);
                } else {
                  this.isSelected = false;
                  this.controller.setAgreementStatus(loginComponentManager.AgreementStatus.NOT_ACCEPTED);
                }
              });
          }
          .padding({ right: 12 })
          .bindPopup(this.showPopUp, {
            message: '请先阅读并同意协议',
            onStateChange: (event) => {
              this.showPopUp = event.isVisible;
            },
            mask: false,
          });

          Row() {
            Text() {
              if (this.privacyText && this.privacyText.length > 0) {
                ForEach(this.privacyText, (item: loginComponentManager.PrivacyText) => {
                  if (item?.type === loginComponentManager.TextType.PLAIN_TEXT && item?.text) {
                    Span(item?.text)
                      .fontColor($r('sys.color.ohos_id_color_text_secondary'))
                      .fontFamily($r('sys.string.ohos_id_text_font_family_regular'))
                      .fontWeight(FontWeight.Regular)
                      .fontSize($r('sys.float.ohos_id_text_size_body3'));
                  } else if (item?.type === loginComponentManager.TextType.RICH_TEXT && item?.text) {
                    Span(item?.text)
                      .fontColor($r('sys.color.ohos_id_color_text_primary'))
                      .fontFamily($r('sys.string.ohos_id_text_font_family_medium'))
                      .fontWeight(FontWeight.Medium)
                      .fontSize($r('sys.float.ohos_id_text_size_body3'))
                      .focusable(true)
                      .focusOnTouch(true)
                      .enabled(this.enableStatus)
                      .id('quickLoginProtocolUrlSpan')
                      .onClick(() => {
                        hilog.info(this.domainId, this.logTag, 'Click protocol url');
                        if (this.enableStatus) {
                          try {
                            this.vm.navStack?.pushPathByName('PrivacyAgreement', undefined);
                            this.jumpToPrivacyWebView(item);
                          } catch (error) {
                            const code: number = error.code;
                            const message: string = error.message;
                            hilog.error(this.domainId, this.logTag,
                              `Failed to jump privacy webview. errCode is ${code}, errMessage is ${message}`);
                          }
                        }
                      });
                  }
                }, (item: loginComponentManager.PrivacyText, index: number) => `${item.text}_${index}}`);
              }
            };
          }
          .constraintSize({ minHeight: 24 });
        }
        .width('100%')
        .margin({ bottom: 30 });
      }
      .width('100%')
      .height('70%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({
        bottom: 30
      })
    }
  }

    @Builder
    @Builder
  buildRegisterContent() {
    Column() {
      // 应用图标 - 减少顶部空间
      Row() {
        Image($r('app.media.app_icon'))
          .width(60)
          .aspectRatio(1)
          .borderRadius(12);
      }
      .justifyContent(FlexAlign.Center)
      .width('100%')
      .padding({ top: 20, bottom: 20 })

      // 注册表单
      Column({ space: 16 }) {
        // 用户名输入框
        Column() {
          Text('用户名')
            .fontSize($r('sys.float.Body_S'))
            .fontColor($r('sys.color.font_primary'))
            .margin({ bottom: 8 });

          TextInput({
            placeholder: '请输入用户名',
            text: this.registerUserName
          })
          .width('100%')
          .height(48)
          .backgroundColor($r('sys.color.comp_background_list_card'))
          .borderRadius(8)
          .padding({ left: 16, right: 16 })
          .onChange((value: string) => {
            this.registerUserName = value;
            if (this.userNameError && value.length >= 2) {
              this.userNameError = '';
            }
          });

          if (this.userNameError) {
            Text(this.userNameError)
              .fontSize($r('sys.float.Body_S'))
              .fontColor(Color.Red)
              .margin({ top: 4 });
          }
        }

        // 邮箱输入框
        Column() {
          Text('邮箱')
            .fontSize($r('sys.float.Body_S'))
            .fontColor($r('sys.color.font_primary'))
            .margin({ bottom: 8 });

          TextInput({
            placeholder: '请输入邮箱地址',
            text: this.registerEmail
          })
          .width('100%')
          .height(48)
          .backgroundColor($r('sys.color.comp_background_list_card'))
          .borderRadius(8)
          .padding({ left: 16, right: 16 })
          .onChange((value: string) => {
            this.registerEmail = value;
            if (this.emailError) {
              const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
              if (emailRegex.test(value)) {
                this.emailError = '';
              }
            }
          });

          if (this.emailError) {
            Text(this.emailError)
              .fontSize($r('sys.float.Body_S'))
              .fontColor(Color.Red)
              .margin({ top: 4 });
          }
        }

        // 手机号输入框
        Column() {
          Text('手机号')
            .fontSize($r('sys.float.Body_S'))
            .fontColor($r('sys.color.font_primary'))
            .margin({ bottom: 8 });

          TextInput({
            placeholder: '请输入手机号',
            text: this.registerPhone
          })
          .width('100%')
          .height(48)
          .backgroundColor($r('sys.color.comp_background_list_card'))
          .borderRadius(8)
          .padding({ left: 16, right: 16 })
          .onChange((value: string) => {
            this.registerPhone = value;
            if (this.phoneError) {
              const phoneRegex = /^1[3-9]\d{9}$/;
              if (phoneRegex.test(value)) {
                this.phoneError = '';
              }
            }
          });

          if (this.phoneError) {
            Text(this.phoneError)
              .fontSize($r('sys.float.Body_S'))
              .fontColor(Color.Red)
              .margin({ top: 4 });
          }
        }

        // 密码输入框
        Column() {
          Text('密码')
            .fontSize($r('sys.float.Body_S'))
            .fontColor($r('sys.color.font_primary'))
            .margin({ bottom: 8 });

          TextInput({
            placeholder: '请输入密码（至少6位）',
            text: this.registerPassword
          })
          .width('100%')
          .height(48)
          .backgroundColor($r('sys.color.comp_background_list_card'))
          .borderRadius(8)
          .padding({ left: 16, right: 16 })
          .type(InputType.Password)
          .onChange((value: string) => {
            this.registerPassword = value;
            if (this.passwordError && value.length >= 6) {
              this.passwordError = '';
            }
          });

          if (this.passwordError) {
            Text(this.passwordError)
              .fontSize($r('sys.float.Body_S'))
              .fontColor(Color.Red)
              .margin({ top: 4 });
          }
        }

        // 确认密码输入框
        Column() {
          Text('确认密码')
            .fontSize($r('sys.float.Body_S'))
            .fontColor($r('sys.color.font_primary'))
            .margin({ bottom: 8 });

          TextInput({
            placeholder: '请再次输入密码',
            text: this.registerConfirmPassword
          })
          .width('100%')
          .height(48)
          .backgroundColor($r('sys.color.comp_background_list_card'))
          .borderRadius(8)
          .padding({ left: 16, right: 16 })
          .type(InputType.Password)
          .onChange((value: string) => {
            this.registerConfirmPassword = value;
            if (this.confirmPasswordError && value === this.registerPassword) {
              this.confirmPasswordError = '';
            }
          });

          if (this.confirmPasswordError) {
            Text(this.confirmPasswordError)
              .fontSize($r('sys.float.Body_S'))
              .fontColor(Color.Red)
              .margin({ top: 4 });
          }
        }
      }
      .width('100%')
      .padding({ left: 20, right: 20 })
      .margin({ top: 10 });

      // 协议同意复选框
      Flex({
        justifyContent: FlexAlign.Center,
        alignItems: ItemAlign.Start,
      })
      {
        Row() {
          Checkbox({ name: 'registerPrivacyCheckbox', group: 'registerPrivacyCheckboxGroup' })
            .width(20)
            .height(20)
            .select(this.agreeToRegisterTerms)
            .onChange((value: boolean) => {
              this.agreeToRegisterTerms = value;
            });
        }
        .padding({ right: 12 });

        Row() {
          Text('我已阅读并同意《用户协议》和《隐私政策》')
            .fontSize($r('sys.float.Body_S'))
            .fontColor($r('sys.color.font_primary'));
        }
      }
      .width('100%')
      .margin({ top: 20, left: 20, right: 20 });

      // 注册按钮
      Button('注册')
        .width('90%')
        .height(48)
        .backgroundColor(this.agreeToRegisterTerms ? '#FFAA00' : $r('sys.color.comp_background_tertiary'))
        .fontColor(Color.White)
        .fontSize($r('sys.float.Body_L'))
        .fontWeight(FontWeight.Medium)
        .borderRadius(24)
        .margin({ top: 30, bottom: 10 })
        .onClick(() => {
          this.handleRegister();
        });


 // 👉 在这里添加查看用户按钮 👈
      Button('👥 查看所有用户')
        .width('90%')
        .height(48)
        .backgroundColor(Color.Green)
        .fontColor(Color.White)
        .fontSize($r('sys.float.Body_L'))
        .borderRadius(24)
        .margin({ bottom: 10 })
        .onClick(async () => {
          console.log('=== 查看所有注册用户 ===');
          try {
            await UserInfo.instance.debugShowMySQLUsers();
            promptAction.showToast({
              message: '用户列表已输出到控制台，请查看日志'
            });
          } catch (error) {
            console.error('查看用户失败:', error);
            promptAction.showToast({
              message: '查看失败'
            });
          }
        });

      // 在合适位置添加重置按钮
      Button('🔄 重置数据库登录状态')
        .width('90%')
        .height(48)
        .backgroundColor(Color.Red)
        .fontColor(Color.White)
        .fontSize($r('sys.float.Body_L'))
        .borderRadius(24)
        .margin({ top: 10, bottom: 10 })
        .onClick(async () => {
          console.log('=== 重置数据库登录状态 ===');
          try {
            await UserInfo.instance.resetAllUserLoginStatus();
            promptAction.showToast({
              message: '已重置所有用户的登录状态'
            });
          } catch (error) {
            console.error('重置失败:', error);
            promptAction.showToast({
              message: '重置失败'
            });
          }
        });


      // 返回登录按钮
      Button('返回登录')
        .width('90%')
        .height(48)
        .backgroundColor(Color.Transparent)
        .fontColor('#FFAA00')
        .fontSize($r('sys.float.Body_L'))
        .margin({ bottom: 20 })
        .onClick(() => {
          this.switchToLogin();
        });
    }
    .width('100%')
  }

  public async obtainAnonymousPhone() {
    const authRequest = new authentication.HuaweiIDProvider().createAuthorizationWithHuaweiIDRequest();
    authRequest.scopes = ['quickLoginAnonymousPhone'];
    authRequest.forceAuthorization = false;
    const controller = new authentication.AuthenticationController();
    try {
      const response: authentication.AuthorizationWithHuaweiIDResponse = await controller.executeRequest(authRequest)
      let openID = response.data?.openID || '';
      let unionID = response.data?.unionID || '';
      this.quickLoginAnonymousPhone = response.data?.extraInfo?.quickLoginAnonymousPhone as string;
    } catch (error) {
      this.getUIContext().getPromptAction().showToast({
        message: '获取匿名手机号失败，使用mock登录'
      })
      this.quickLoginAnonymousPhone = 'a00****0000';
    }
  }
}