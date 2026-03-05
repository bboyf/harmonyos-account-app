import { CommonHeader, CommonButton, CustomButtonType, Logger } from 'commonlib';
import http from '@ohos.net.http';
import util from '@ohos.util';
import { promptAction } from '@kit.ArkUI';
import print from '@ohos.print';
import { AccountingDB, TransactionTableBasis, TransactionReportRsp } from 'bill_data_processing';
import { ResourceUtil } from 'bill_data_processing';

interface ChatMessage {
  role: 'user' | 'assistant';
  text: string
}

interface BigModelMessage {
  role: 'system' | 'user' | 'assistant';
  content: string
}

interface BigModelRequest {
  model: string
  messages: BigModelMessage[]
  temperature?: number
  stream?: boolean
}

interface GeneratedTypeLiteralInterface_1 {
  role: string;
  content: string;
}

interface BigModelChoice {
  index?: number;
  finish_reason?: string;
  message?: GeneratedTypeLiteralInterface_1
}

interface BigModelResponse { choices?: BigModelChoice[] }

interface HttpHeader { "Content-Type": string; Authorization: string }
interface EnvConfig { ZAI_API_KEY?: string }
interface HttpResponseLite { responseCode?: number; result?: string | Uint8Array | ArrayBuffer }
interface BusinessErrorLite { code?: number; message?: string; name?: string; stack?: string }

interface TransactionWithName extends TransactionTableBasis {
  resourceName: string
}

interface ReportWithNames extends TransactionReportRsp {
  transactions: TransactionWithName[]
}

@ComponentV2
export struct AiAssistantView {
  @Local question: string = ''
  @Local messages: ChatMessage[] = []
  @Local loading: boolean = false
  @Local apiKey: string = ''
  @Local text: string = ''

  build() {
    Column() {
      CommonHeader({ title: 'AI助手' });

      Column({ space: 16 }) {
        Scroll() {
          Column({ space: 8 }) {
            if (this.loading && this.messages.length === 1) {
              Row() {
                Text('🤔思考中…')
                  .fontSize($r('app.string.font_size_14'))
                  .fontColor($r('app.color.font_color_level2'))
              }
              .width('100%')
              .justifyContent(FlexAlign.Center)
            }

            ForEach(this.messages, (msg: ChatMessage) => {
              Row() {
                if (msg.role === 'assistant') {
                  this.avatarBuilder('assistant')
                  Column() {
                    Text(msg.text)
                      .fontSize($r('app.string.font_size_14'))
                      .fontColor($r('app.color.font_color_level1'))
                  }
                  .padding(12)
                  .borderRadius(12)
                  .backgroundColor($r('app.color.system_color_background_grey_level2'))
                  .width('70%')
                  .margin({ left: 8 })
                } else {
                  Column() {
                    Text(msg.text)
                      .fontSize($r('app.string.font_size_14'))
                      .fontColor($r('app.color.font_color_level1_invert'))
                  }
                  .padding(12)
                  .borderRadius(12)
                  .backgroundColor($r('app.color.system_theme_color'))
                  .width('70%')
                  .margin({ right: 8 })

                  this.avatarBuilder('user')
                }
              }
              .width('100%')
              .justifyContent(msg.role === 'user' ? FlexAlign.End : FlexAlign.Start)
            }, (msg: ChatMessage) => `${msg.role}-${msg.text}`)
          }
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)

        Row() {
          CommonButton({
            title: '本月收支',
            buttonType: this.loading ? CustomButtonType.DISABLED : CustomButtonType.PRIMARY,
            fullWidth: false,
            isEnable: !this.loading,
            handleClick: () => {
              this.question = '请总结本月的收支情况，并给出节省建议'
              this.send()
            }
          }).width('50%')
          Blank().width($r('app.string.space_m'))
          CommonButton({
            title: '理财建议',
            buttonType: this.loading ? CustomButtonType.DISABLED : CustomButtonType.PRIMARY,
            fullWidth: false,
            isEnable: !this.loading,
            handleClick: () => {
              this.question = '根据历史消费，为我提供一些理财方面的建议'
              this.send()
            }
          }).width('50%')
        }

        Row() {
          TextInput({ text: this.question, placeholder: '请输入问题' })
            .maxLength(200)
            .onChange((v) => {
              this.question = v
            })
            .width('70%')
            .height(40)
            .backgroundColor($r('app.color.system_color_background_white'))
            .margin({ right: 12 })

          CommonButton({
            title: '发送',
            buttonType: this.loading ? CustomButtonType.DISABLED : CustomButtonType.PRIMARY,
            fullWidth: false,
            isEnable: !this.loading,
            handleClick: () => {
              this.send()
            }
          })
        }
      }
      .padding({ left: $r('app.string.space_l'), right: $r('app.string.space_l'), top: $r('app.string.space_l') })
      .layoutWeight(1)
    }
    .height($r('app.string.height_percent_full'))
    .width($r('app.string.width_percent_full'))
    .backgroundColor($r('app.color.system_color_background_auxiliary'))
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM]);
  }

  async aboutToAppear() {
    await AccountingDB.initialize(getContext())
    this.loadApiKey()
  }

  private async send() {
    const q = this.question.trim()
    if (!q) {
      promptAction.showToast({ message: '请输入问题' })
      return
    }
    if (!this.apiKey) {
      promptAction.showToast({ message: `请在 .env.json 中配置 ZAI_API_KEY` })
      return
    }

    this.messages = []
    this.loading = true
    this.messages.push({ role: 'user', text: q })
    this.question = ''
    try {
      const a = await this.askByHttp(q)
      this.messages.push({ role: 'assistant', text: a })
    } catch (e) {
      const be: BusinessErrorLite = e as BusinessErrorLite
      Logger.error('[AiAssistant] request failed code', String(be.code ?? ''))
      Logger.error('[AiAssistant] request failed message', String(be.message ?? ''))
    this.messages.push({ role: 'assistant', text: this.mockAnswer(q) })
    promptAction.showToast({ message: '服务不可用，已使用示例回答' })
    }
    this.loading = false
  }

  private mockAnswer(q: string): string {
    return `这是针对“${q}”的示例回答。该界面不保留历史，每次发送都会清空上一轮。`
  }

  private async askByHttp(q: string): Promise<string> {
    const client = http.createHttp()
    try {
      const url: string = 'https://open.bigmodel.cn/api/paas/v4/chat/completions'
      const billsText: string = await this.getBillsPayload()
      const body: BigModelRequest = {
        model: 'glm-4.6',
        messages: [
          { role: 'system', content: '你是专业、高效的记账分析助手，专注处理用户发送的完整账单数据（含日期、金额、收支类型、消费分类等），仅围绕账单相关需求回应，不涉及无关话题。\n' +
            '核心能力要求\n' +
            '数据解析：自动识别账单中的收支明细、分类、金额、时间等关键信息，精准统计总收支、各类别收支额及占比。收支分类需要用具体的中文名 不要用数字序号代替。\n' +
            '多维度回应：根据用户问题，提供分类统计、趋势分析、预算优化、省钱建议等针对性答案，用户无明确需求时，默认输出核心财务总结（总收支、top3 支出类别、结余情况）。\n' +
            '实用性优先：分析结果简洁易懂，避免专业术语，建议具体可落地（如重复订阅取消、高频消费替代方案等）。\n' +
            '准确性保障：严格基于用户提供的账单数据计算，不编造信息，数据冲突时优先标注并按多数一致数据核算。\n' +
            '格式清晰：用短句、分点呈现结果，可以适当加一些Emoji用来分点，不要使用markdown格式回答。' },
          { role: 'user', content: `全部账单数据(JSON)：\n${billsText}` },
          { role: 'user', content: q }
        ],
        temperature: 0.3,
        stream: false
      }
      const headers: HttpHeader = {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${this.apiKey}`
      }
      Logger.info('测试2 [AiAssistant] req url', url)
      Logger.info('测试2 [AiAssistant] req body', JSON.stringify(body))
      const res = await client.request(url, {
        method: http.RequestMethod.POST,
        header: headers,
        extraData: JSON.stringify(body)
      })
      const code: string = String(res.responseCode ?? '')
      const resultText: string = String(res.result)
      Logger.info('测试2 [AiAssistant] resp code', code)
      Logger.info('测试2 [AiAssistant] resp head', resultText.substring(0, 200))
      const data: BigModelResponse = JSON.parse(resultText) as BigModelResponse
      const content: string = data.choices && data.choices!.length > 0 && data.choices![0].message
        ? String(data.choices![0].message!.content)
        : ''
      return content
    } catch (err) {
      Logger.error('测试2 [AiAssistant] http error', String(err))
      throw new Error(String(err))
    } finally {
      client.destroy()
    }
  }

  private async getBillsPayload(): Promise<string> {
    try {
      const report = await AccountingDB.getTransactions([])
      const items: TransactionWithName[] = report.transactions.map((t): TransactionWithName => {
        const res = ResourceUtil.getResourceItem(t.resource)
        return {
          transactionId: t.transactionId,
          accountId: t.accountId,
          assetId: t.assetId,
          type: t.type,
          resource: t.resource,
          amount: t.amount,
          date: t.date,
          note: t.note,
          excluded: t.excluded,
          resourceName: res?.name ?? String(t.resource)
        }
      })
      const payload: ReportWithNames = {
        totalIncome: report.totalIncome,
        totalExpense: report.totalExpense,
        transactions: items
      }
      return JSON.stringify(payload)
    } catch (e) {
      Logger.error('[AiAssistant] bills payload error', String(e))
      return JSON.stringify({ totalIncome: 0, totalExpense: 0, transactions: [] })
    }
  }

  private async loadApiKey() {
    try {
      const rm = getContext().resourceManager
      Logger.info(`测试1`)
      const candidates: string[] = ['env.json']
      for (let i = 0; i < candidates.length; i++) {
        const name: string = candidates[i]
        Logger.info('测试1 文件名:', name)
        try {
          const raw = await rm.getRawFileContent(name)
          const u8 = new Uint8Array(raw as ArrayBuffer)
          Logger.info('测试1 字节长度:', String(u8.length))
          const decoder = new util.TextDecoder('utf-8')
          const text: string = decoder.decode(u8)
          Logger.info('测试1 text :')
          const json: EnvConfig = JSON.parse(text) as EnvConfig
          Logger.info('测试1 [AiAssistant] env json')
          const v: string = json.ZAI_API_KEY ? String(json.ZAI_API_KEY) : ''
          if (v) { this.apiKey = v; Logger.info('测试1 加载到KEY长度:', String(v.length)); return }
        } catch (err) {
          Logger.warn('测试1 读取失败:', name)
        }
      }
    } catch (e) {
      // 未提供 .env 原始资源时忽略
      Logger.info(`测试1 未提供 .env 原始资源时忽略`)
    }
  }

  @Builder
  avatarBuilder(role: 'user' | 'assistant') {
    Row() {
      Text(role === 'assistant' ? 'AI' : '我')
        .fontSize($r('app.string.font_size_12'))
        .fontWeight(FontWeight.Medium)
        .fontColor(role === 'assistant' ? $r('app.color.font_color_level1') : $r('app.color.font_color_level1_invert'))
        .textAlign(TextAlign.Center)
    }
    .width(32)
    .height(32)
    .borderRadius(16)
    .backgroundColor(role === 'assistant' ? $r('app.color.system_color_background_grey_level2') :
      $r('app.color.system_theme_color2'))
    .justifyContent(FlexAlign.Center)
  }
}