import SwiftUI

struct ExportSheet: View {
    @Binding var isPresented: Bool
    @Binding var exportFormat: ExportFormat
    let selectedCount: Int
    let onExport: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("导出截图")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("已选择 \(selectedCount) 张截图")
                .foregroundColor(.secondary)
            
            VStack(alignment: .leading, spacing: 12) {
                Text("导出格式")
                    .font(.headline)
                
                Picker("", selection: $exportFormat) {
                    ForEach(ExportFormat.allCases) { format in
                        Text(format.rawValue).tag(format)
                    }
                }
                .pickerStyle(.radioGroup)
                .labelsHidden()
            }
            
            HStack {
                Spacer()
                
                Button("取消") {
                    isPresented = false
                }
                .keyboardShortcut(.cancelAction)
                
                Button("导出") {
                    onExport()
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding()
        .frame(width: 400)
    }
}
