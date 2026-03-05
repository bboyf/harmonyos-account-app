import { promptAction } from '@kit.ArkUI';
// import { FileUtils } from '@ohos_agcit/daily_schedule_common_lib';

@ObservedV2
export class SettingViewModel {
  @Trace cacheSize: string = '0';
  @Trace isLoading: boolean = false;

  getCacheSize(): void {
    // 暂时简化实现，返回固定值
    console.info('SettingVM', '缓存功能暂时不可用');
    this.cacheSize = '0';
    // 如果需要实现缓存功能，可以使用以下 HarmonyOS API：
    // import { storageStatistics } from '@kit.CoreFileKit';
    // storageStatistics.getCurrentBundleStats().then((bundleStats) => {
    //   this.cacheSize = (bundleStats.cacheSize / 1024 / 1024).toFixed(2);
    // });
  }

  // 清除缓存
  clearCache(): void {
    console.info('SettingVM', '缓存功能暂时不可用');
    promptAction.showToast({ message: '缓存功能暂未实现' });
    this.cacheSize = '0';
    // 如果需要实现清除缓存功能，可以使用以下 HarmonyOS API：
    // import fs from '@ohos.file.fs';
    // const cacheDir = getContext().cacheDir;
    // fs.listFile(cacheDir).then((filenames) => {
    //   // 实现文件删除逻辑
    // });
  }

  getCacheLabel(): string {
    return `${this.cacheSize}M`;
  }
}