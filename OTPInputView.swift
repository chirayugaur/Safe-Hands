import SwiftUI

struct OTPInputView: View {
    @Binding var otp: String
    @FocusState private var isOTPFocused: Bool
    
    let digitCount: Int = 6
    
    var body: some View {
        HStack(spacing: 12) {
            ForEach(0..<digitCount, id: \.self) { index in
                OTPDigitField(
                    digit: getDigit(at: index),
                    isActive: isOTPFocused && index == min(otp.count, digitCount - 1),
                    isFilled: index < otp.count
                )
                // removed per-digit focus; using single hidden field
                .onTapGesture {
                    isOTPFocused = true
                }
            }
        }
        .background(
            TextField("", text: $otp)
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .focused($isOTPFocused)
                .frame(width: 0, height: 0)
                .opacity(0.01)
        )
        .onAppear {
            isOTPFocused = true
        }
        .onChange(of: otp) { _, newValue in
            handleOTPChange(newValue)
        }
    }
    
    private func getDigit(at index: Int) -> String {
        guard index < otp.count else { return "" }
        let digitIndex = otp.index(otp.startIndex, offsetBy: index)
        return String(otp[digitIndex])
    }
    
    private func handleOTPChange(_ newValue: String) {
        let filtered = newValue.filter { $0.isNumber }
        if filtered.count <= digitCount {
            otp = filtered
        } else {
            otp = String(filtered.prefix(digitCount))
        }
    }
}

struct OTPDigitField: View {
    let digit: String
    let isActive: Bool
    let isFilled: Bool
    
    var body: some View {
        ZStack {
            // Background
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6))
                .frame(width: 45, height: 60)
            
            // Border
            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    isActive ? Color.accentColor : (isFilled ? Color.accentColor.opacity(0.3) : Color.clear),
                    lineWidth: 2
                )
                .frame(width: 45, height: 60)
            
            // Digit text
            Text(digit)
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            // Invisible text field removed; input captured by hidden parent field
        }
        .animation(.easeInOut(duration: 0.2), value: isActive)
        .animation(.easeInOut(duration: 0.2), value: isFilled)
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 30) {
        OTPInputView(otp: .constant(""))
        OTPInputView(otp: .constant("123"))
        OTPInputView(otp: .constant("123456"))
    }
    .padding()
}