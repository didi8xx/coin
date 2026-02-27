import SwiftUI
import Charts

struct CoinChartView: View {
    let history: [PricePoint]
    
    var body: some View {
        Chart {
            ForEach(history) { point in
                LineMark(
                    x: .value("时间", point.timestamp),
                    y: .value("价格", point.price)
                )
                .interpolationMethod(.catmullRom) // 让线条更平滑（高级感）
                .foregroundStyle(Color.green)
                
                AreaMark(
                    x: .value("时间", point.timestamp),
                    y: .value("价格", point.price)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(LinearGradient(
                    colors: [Color.green.opacity(0.3), Color.green.opacity(0.0)],
                    startPoint: .top,
                    endPoint: .bottom
                ))
            }
        }
        // 隐藏坐标轴，让列表看起来更整洁
        .chartXAxis(.hidden)
        .chartYAxis(.hidden)
        .chartYScale(domain: .automatic(includesZero: false))
    }
}