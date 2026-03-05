import { BreakpointType, GlobalInfoModel } from '@ohos_agcit/daily_schedule_utils';
import { UserInfo } from 'aggregated_login';
import { MainEntryVM } from 'E:\\First-year_graduate_courses\\HarmonyOS\\code\\homework_end\\products\\entry\\src\\main\\ets\\viewmodels\\MainEntryVM.ets';
import { AppStorageV2, promptAction } from '@kit.ArkUI';
import { AvoidArea } from '@ohos_agcit/daily_schedule_component_lib';

@Builder
export function RegisterPageBuilder() {
  RegisterPage();
}

@ComponentV2
export struct RegisterPage {
  vm: MainEntryVM = MainEntryVM.instance;
  @Consumer('appPathStack') appPathStack: NavPathStack = new NavPathStack();
  private userInfo: UserInfo = UserInfo.instance;
  @Local avoidArea: AvoidArea = AppStorageV2.connect(AvoidArea, () => new AvoidArea(0, 0))!;
  @Local globalInfo: GlobalInfoModel =
    AppStorageV2.connect<GlobalInfoModel>(GlobalInfoModel, () => new GlobalInfoModel())!;

  // 注册表单数据
  @Local userName: string = '';
  @Local email: string = '';
  @Local phone: string = '';
  @Local password: string = '';
  @Local confirmPassword: string = '';
  @Local agreeToTerms: boolean = false;

  // 验证状态
  @Local userNameError: string = '';
  @Local emailError: string = '';
  @Local phoneError: string = '';
  @Local passwordError: string = '';
  @Local confirmPasswordError: string = '';

  @Builder
  titleBar() {
    Row() {
      Text('用户注册')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .width('100%')
        .textAlign(TextAlign.Center);
    }
    .height('8%')
    .width('100%')
    .margin({ bottom: 16 })
  }

  // 表单验证方法
  validateForm(): boolean {
    let isValid = true;

    // 用户名验证
    if (this.userName.length < 2) {
      this.userNameError = '用户名至少2个字符';
      isValid = false;
    } else {
      this.userNameError = '';
    }

    // 邮箱验证
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailRegex.test(this.email)) {
      this.emailError = '请输入有效的邮箱地址';
      isValid = false;
    } else {
      this.emailError = '';
    }

    // 手机号验证
    const phoneRegex = /^1[3-9]\d{9}$/;
    if (!phoneRegex.test(this.phone)) {
      this.phoneError = '请输入有效的手机号';
      isValid = false;
    } else {
      this.phoneError = '';
    }

    // 密码验证
    if (this.password.length < 6) {
      this.passwordError = '密码至少6个字符';
      isValid = false;
    } else {
      this.passwordError = '';
    }

    // 确认密码验证
    if (this.password !== this.confirmPassword) {
      this.confirmPasswordError = '两次输入的密码不一致';
      isValid = false;
    } else {
      this.confirmPasswordError = '';
    }

    return isValid;
  }

  // 注册处理
  handleRegister() {
    if (!this.agreeToTerms) {
      promptAction.showToast({
        message: '请先同意用户协议和隐私政策'
      });
      return;
    }

    if (!this.validateForm()) {
      return;
    }

    // 模拟注册成功
    // this.userInfo.register(this.userName, this.email, this.phone, this.password);

    promptAction.showToast({
      message: '注册成功！'
    });

    // 返回上一页
    this.vm.navStack.pop();
  }

  build() {
    NavDestination() {
      Column() {
        this.titleBar();

        Scroll() {
          Column() {
            // 应用图标
            Row() {
              Image($r('app.media.app_icon'))
                .width(80)
                .aspectRatio(1)
                .borderRadius(16)
                .margin({ bottom: 20 });
            }
            .justifyContent(FlexAlign.Center)
            .width('100%')
            .margin({ top: 40 });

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
                  text: this.userName
                })
                  .width('100%')
                  .height(48)
                  .backgroundColor($r('sys.color.comp_background_list_card'))
                  .borderRadius(8)
                  .padding({ left: 16, right: 16 })
                  .onChange((value: string) => {
                    this.userName = value;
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
                  text: this.email
                })
                  .width('100%')
                  .height(48)
                  .backgroundColor($r('sys.color.comp_background_list_card'))
                  .borderRadius(8)
                  .padding({ left: 16, right: 16 })
                  .onChange((value: string) => {
                    this.email = value;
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
                  text: this.phone
                })
                  .width('100%')
                  .height(48)
                  .backgroundColor($r('sys.color.comp_background_list_card'))
                  .borderRadius(8)
                  .padding({ left: 16, right: 16 })
                  .onChange((value: string) => {
                    this.phone = value;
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
                  text: this.password
                })
                  .width('100%')
                  .height(48)
                  .backgroundColor($r('sys.color.comp_background_list_card'))
                  .borderRadius(8)
                  .padding({ left: 16, right: 16 })
                  .type(InputType.Password)
                  .onChange((value: string) => {
                    this.password = value;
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
                  text: this.confirmPassword
                })
                  .width('100%')
                  .height(48)
                  .backgroundColor($r('sys.color.comp_background_list_card'))
                  .borderRadius(8)
                  .padding({ left: 16, right: 16 })
                  .type(InputType.Password)
                  .onChange((value: string) => {
                    this.confirmPassword = value;
                    if (this.confirmPasswordError && value === this.password) {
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
            .margin({ top: 20 });

            // 协议同意复选框
            Flex({
              justifyContent: FlexAlign.Center,
              alignItems: ItemAlign.Start,
            }) {
              Row() {
                Checkbox({ name: 'agreeCheckbox', group: 'agreeCheckboxGroup' })
                  .width(20)
                  .height(20)
                  .select(this.agreeToTerms)
                  .onChange((value: boolean) => {
                    this.agreeToTerms = value;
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
              .backgroundColor(this.agreeToTerms ? '#FFAA00' : $r('sys.color.comp_background_tertiary'))
              .fontColor(Color.White)
              .fontSize($r('sys.float.Body_L'))
              .fontWeight(FontWeight.Medium)
              .borderRadius(24)
              .margin({ top: 40, bottom: 40 })
              .onClick(() => {
                this.handleRegister();
              });

            Blank();
          }
        }
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
      }
      .width('100%')
      .height('100%')
      .padding(new BreakpointType<Padding>({
        sm: {
          left: $r('sys.float.padding_level8'),
          right: $r('sys.float.padding_level8'),
        },
        md: {
          left: $r('sys.float.padding_level12'),
          right: $r('sys.float.padding_level12'),
        },
        lg: {
          left: $r('sys.float.padding_level16'),
          right: $r('sys.float.padding_level16'),
        },
      }).getValue(this.globalInfo.currentBreakpoint))
      .padding({ top: px2vp(this.avoidArea.topRectHeight) })
      .backgroundColor($r('sys.color.background_secondary'))
    }
    .backgroundColor($r('sys.color.background_secondary'))
    .onBackPressed(() => {
      this.vm.navStack.pop();
      return true;
    })
    .hideTitleBar(false);
  }
}