import { Channel, NavParam } from '../model/Index';
import { Constants, LoginType } from '../common/Constant';
import { AggregatedLoginVM } from '../viewmodel/AggregatedLoginVM';
import { AgreePrivacyBox } from './AgreePrivacyBox';
import { LoginSheetUtils } from '../utils/LoginSheetUtils';
import { AvoidArea } from '@ohos_agcit/daily_schedule_component_lib';
import { AppStorageV2 } from '@kit.ArkUI';

@Builder
export function OtherLoginPageBuilder() {
  OtherLoginPage()
}

@Entry
@ComponentV2
export struct OtherLoginPage {
  vm: AggregatedLoginVM = AggregatedLoginVM.getInstance(false);
  @Local routerModule: NavPathStack = new NavPathStack();
  @Local avoidArea: AvoidArea = AppStorageV2.connect(AvoidArea, () => new AvoidArea(0, 0))!;
  @Local loginMode: string = 'sms'; // 'sms' 或 'password'
  @Local password: string = '';
  pageParam: NavParam = new NavParam();
  aboutToAppear(): void {
    this.vm.registerOnWXRespCallback();
  }

  aboutToDisappear(): void {
    this.vm.unregisterOnWXRespCallback();
  }

    @Builder
  coreInfo() {
    Column() {
      Scroll() {
        Column() {
          if (this.pageParam.isSheet) {
            Column().height(Constants.SHEET_TITLE_H)
          } else {
            Column()
              .layoutWeight(1)
              .constraintSize({
                minHeight: Constants.MIN_HEIGHT_8
              })
          }

          Image(this.pageParam.icon)
            .width(Constants.ICON_WIDTH)
            .height(Constants.ICON_HEIGHT)
            .draggable(false)
            .copyOption(CopyOptions.None)

          TextInput({
            placeholder: $r('app.string.mobile_number'),
            text: this.pageParam.isPersistence ? this.vm.persistenceData.phoneNumber : this.vm.phoneNum
          })
            .width(Constants.FULL_PERCENT)
            .height(Constants.INPUT_HEIGHT)
            .constraintSize({ maxWidth: Constants.MAX_WIDTH })
            .fontSize($r('sys.float.Body_L'))
            .fontColor($r('sys.color.font_primary'))
            .borderRadius($r('app.float.radius_20'))
            .backgroundColor($r('sys.color.background_primary'))
            .placeholderColor($r('sys.color.font_secondary'))
            .placeholderFont({ size: $r('sys.float.Body_L') })
            .onChange((value) => {
              if (this.pageParam.isPersistence) {
                this.vm.persistenceData.phoneNumber = value
              } else {
                this.vm.phoneNum = value
              }
            })
            .margin({ top: Constants.CONTENT_MARGIN_TOP })
            .padding({
              top: Constants.PADDING_INPUT,
              bottom: Constants.PADDING_INPUT,
              left: Constants.PADDING_L,
              right: Constants.PADDING_L
            })

          // 登录方式选择
          Row({ space: Constants.SPACE_M }) {
                    Text('短信登录')
              .fontSize($r('sys.float.Body_M'))
              .fontColor(this.loginMode === 'sms' ? $r('app.color.system_theme_color') : $r('sys.color.font_tertiary'))
              .fontWeight(this.loginMode === 'sms' ? FontWeight.Medium : FontWeight.Regular)
              .onClick(() => {
                this.loginMode = 'sms';
                this.vm.loginMode = 'sms';
              })

            Text('密码登录')
              .fontSize($r('sys.float.Body_M'))
              .fontColor(this.loginMode === 'password' ? $r('app.color.system_theme_color') : $r('sys.color.font_tertiary'))
              .fontWeight(this.loginMode === 'password' ? FontWeight.Medium : FontWeight.Regular)
              .onClick(() => {
                this.loginMode = 'password';
                this.vm.loginMode = 'password';
              })
          }
          .width(Constants.FULL_PERCENT)
          .constraintSize({ maxWidth: Constants.MAX_WIDTH })
          .margin({ top: Constants.PADDING_M })
          .justifyContent(FlexAlign.Center)

          // 根据登录方式显示不同的输入框
          if (this.loginMode === 'sms') {
            // 短信验证码输入框
            Stack({ alignContent: Alignment.End }) {
              TextInput({ text: $$this.vm.verifyCode, placeholder: $r('app.string.verification_code') })
                .layoutWeight(1)
                .fontSize($r('sys.float.Body_L'))
                .fontColor($r('sys.color.font_primary'))
                .backgroundColor(Color.Transparent)
                .placeholderColor($r('sys.color.font_secondary'))
                .placeholderFont({ size: $r('sys.float.Body_L') })
                .onChange((value) => this.vm.verifyCode = value)
                .textAlign(TextAlign.Start)
                .padding({
                  top: Constants.PADDING_INPUT,
                  bottom: Constants.PADDING_INPUT,
                  left: Constants.PADDING_L,
                  right: Constants.PADDING_L
                })

              if (this.vm.verifyCodeTime === 0) {
                Text($r('app.string.obtaining_verification_code'))
                  .fontColor($r('sys.color.warning'))
                  .fontSize($r('sys.float.Body_L'))
                  .textAlign(TextAlign.End)
                  .padding({ right: Constants.PADDING_L })
                  .onClick(() => {
                    this.vm.getVerifyCode()
                  });
              } else {
                Row() {
                  Text(`${this.vm.verifyCodeTime}`)
                    .fontColor($r('sys.color.warning'))
                    .fontSize($r('sys.float.Body_L'))
                  Text($r('app.string.obtain_in_seconds'))
                    .fontColor($r('sys.color.warning'))
                    .fontSize($r('sys.float.Body_L'))
                }
                .padding({ right: Constants.PADDING_L })
              }
            }
            .width(Constants.FULL_PERCENT)
            .height(Constants.INPUT_HEIGHT)
            .constraintSize({ maxWidth: Constants.MAX_WIDTH })
            .backgroundColor($r('sys.color.background_primary'))
            .borderRadius($r('app.float.radius_20'))
            .margin({
              top: Constants.PADDING_M,
            })
          } else {
            // 密码输入框
            TextInput({
              placeholder: '请输入密码',
              text: this.password
            })
            .width(Constants.FULL_PERCENT)
            .height(Constants.INPUT_HEIGHT)
            .constraintSize({ maxWidth: Constants.MAX_WIDTH })
            .fontSize($r('sys.float.Body_L'))
            .fontColor($r('sys.color.font_primary'))
            .borderRadius($r('app.float.radius_20'))
            .backgroundColor($r('sys.color.background_primary'))
            .placeholderColor($r('sys.color.font_secondary'))
            .placeholderFont({ size: $r('sys.float.Body_L') })
            .type(InputType.Password)
            .onChange((value) => {
              this.password = value;
              this.vm.password = value;
            })
            .margin({ top: Constants.PADDING_M })
            .padding({
              top: Constants.PADDING_INPUT,
              bottom: Constants.PADDING_INPUT,
              left: Constants.PADDING_L,
              right: Constants.PADDING_L
            })
          }

          Button() {
            Row({ space: Constants.SPACE_S }) {
              LoadingProgress()
                .width(Constants.BACK_WIDTH)
                .aspectRatio(1)
                .color($r('sys.color.icon_on_primary'))
                .visibility(this.vm.isLoading ? Visibility.Visible : Visibility.None)
              Text($r('app.string.login'))
                .fontSize($r('sys.float.Body_L'))
                .fontColor($r('sys.color.font_on_primary'))
                .fontWeight(FontWeight.Medium)
            }
          }
          .width(Constants.FULL_PERCENT)
          .height(Constants.BTN_HEIGHT)
          .constraintSize({ maxWidth: Constants.MAX_WIDTH })
          .backgroundColor(this.pageParam.themeColor)
          .fontColor($r('sys.color.font_on_primary'))
          .margin({ top: Constants.LOGIN_MARGIN_TOP })
          .enabled(!this.vm.isLoading)
          .onClick(() => {
            if (this.loginMode === 'password') {
              this.vm.clickPasswordLoginButton();
            } else {
              this.vm.clickLogInButton();
            }
          })

          Text($r('app.string.login_in_other'))
            .height(Constants.TEXT_HEIGHT)
            .fontSize($r('app.float.fontsize_12'))
            .fontColor($r('sys.color.font_tertiary'))
            .margin({ top: Constants.BTN_HEIGHT })

          Row({ space: Constants.ROW_SPACE }) {
            Column({ space: Constants.PADDING_S }) {
              Image($r('app.media.huawei_count'))
                .width(Constants.IMAGE_WIDTH)
                .height(Constants.IMAGE_HEIGHT)
                .objectFit(ImageFit.Cover);
              Text($r('app.string.quickly_login'))
                .fontSize($r('app.float.fontsize_10'))
                .fontColor($r('sys.color.font_tertiary'))
            }
            .width(Constants.COMB_WIDTH)
            .onClick(() => {
              this.routerModule.pop();
            })

            Column({space: Constants.PADDING_S }) {
              Image($r('app.media.ic_wechat'))
                .width(Constants.IMAGE_WIDTH)
                .draggable(false)
              Text('微信')
                .fontSize($r('sys.float.Caption_L'))
                .fontColor($r('sys.color.font_tertiary'))
            }
            .width(Constants.COMB_WIDTH)
            .onClick(() => {
              this.vm.wxLogin();
            })

            ForEach(this.pageParam.loginTypes, (item: Channel) => {
              Column({ space: Constants.PADDING_S }) {
                Image(item.icon)
                  .width(Constants.IMAGE_WIDTH)
                  .height(Constants.IMAGE_HEIGHT)
                  .objectFit(ImageFit.Cover);
                Text(item.name)
                  .fontSize($r('app.float.fontsize_10'))
                  .fontColor($r('sys.color.font_tertiary'))
              }
              .width(Constants.COMB_WIDTH)
              .onClick(() => {
                if (item.type === LoginType.WECHAT) {
                  this.vm.wechatLogin(item.extraInfo);
                }
              })
            }, (item: Channel) => item.name)
          }
          .margin({ top: Constants.PADDING_M })

          Column().layoutWeight(3)
            .constraintSize({ minHeight: Constants.MIN_HEIGHT_12 })
        }
      }
      .layoutWeight(1)
      .align(Alignment.Top)
      .scrollBar(BarState.Off)

      AgreePrivacyBox({
        themeColor: this.pageParam.themeColor,
        privacyContent: this.pageParam.privacyContent,
        routerModule: this.routerModule,
        isSheet: this.pageParam.isSheet,
        sheetType: LoginSheetUtils.sheetParams.sheetType,
      })
        .constraintSize({ maxWidth: Constants.MAX_WIDTH })
        .height(Constants.SHEET_TITLE_H)
        .width(Constants.FULL_PERCENT)
        .padding({
          top: Constants.PADDING_M,
          bottom: Constants.PADDING_M,
        })
    }
    .backgroundColor($r('sys.color.background_secondary'))
    .alignItems(HorizontalAlign.Center)
    .padding({
      left: Constants.PADDING_L, right: Constants.PADDING_L,
      bottom: this.pageParam.isSheet ? Constants.WINDOW_BOTTOM_PADDING : Constants.ZERO
    })
    .layoutWeight(1)
  }

  build() {
    NavDestination() {
      Scroll() {
        Column() {
          if (!this.pageParam.isSheet) {
            Row() {
              Button({ type: ButtonType.Circle }) {
                SymbolGlyph($r('sys.symbol.chevron_backward'))
                  .fontColor([$r('sys.color.icon_primary')])
                  .fontSize(Constants.BACK_WIDTH)
              }
              .width(Constants.BACK_BACKGROUND_WIDTH)
              .height(Constants.BACK_BACKGROUND_HEIGHT)
              .backgroundColor($r('sys.color.comp_background_tertiary'))
              .onClick(() => {
                this.routerModule.pop();
              })
            }
            .padding({ left: Constants.PADDING_L, right: Constants.PADDING_L })
            .width(Constants.FULL_PERCENT)
            .height(Constants.SHEET_TITLE_H)
          }
          this.coreInfo()
        }
        .height(Constants.FULL_PERCENT)
        .width(Constants.FULL_PERCENT)
      }
    }
    .padding({ top: px2vp(this.avoidArea.topRectHeight) })
    .backgroundColor($r('sys.color.background_secondary'))
    .hideTitleBar(true)
    .onReady((ctx: NavDestinationContext) => {
      this.routerModule = ctx.pathStack;
      this.pageParam = ctx.pathInfo.param as NavParam;
    })
  }
}