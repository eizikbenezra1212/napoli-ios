import SwiftUI

struct CourierLoginView: View {
    @EnvironmentObject var store: CourierStore
    @State private var phoneInput: String = ""
    @State private var nameInput: String = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Brand header
                VStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(NapoliTheme.basil)
                            .frame(width: 84, height: 84)
                        Image(systemName: "bicycle")
                            .font(.system(size: 38, weight: .bold))
                            .foregroundStyle(.white)
                    }

                    Text("נאפולי שליחים")
                        .font(.largeTitle.weight(.black))
                        .foregroundStyle(NapoliTheme.espresso)

                    HStack(spacing: 6) {
                        Image(systemName: "box.truck.fill")
                            .font(.caption.weight(.bold))
                        Text("משלוחים בלבד")
                            .font(.subheadline.weight(.bold))
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(NapoliTheme.crimson)
                    .foregroundStyle(.white)
                    .clipShape(Capsule())

                    Text("הזן את מספר הטלפון שלך כדי לקבל משלוחים אוטומטית ולעקוב אחרי כל משלוח אחד־אחד")
                        .font(.subheadline)
                        .foregroundStyle(NapoliTheme.mutedText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                }
                .padding(.top, 36)

                // Form card
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("מספר טלפון של השליח *")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(NapoliTheme.espresso)

                        TextField("0501234567", text: $phoneInput)
                            .keyboardType(.phonePad)
                            .textContentType(.telephoneNumber)
                            .multilineTextAlignment(.leading)
                            .font(.title3.weight(.bold))
                            .padding(14)
                            .background(NapoliTheme.warmSurface)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(NapoliTheme.border, lineWidth: 1)
                            )
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("שם (אופציונלי)")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(NapoliTheme.espresso)

                        TextField("למשל: דני", text: $nameInput)
                            .font(.body)
                            .padding(14)
                            .background(NapoliTheme.warmSurface)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(NapoliTheme.border, lineWidth: 1)
                            )
                    }

                    if let err = store.errorMessage {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                            Text(err)
                                .font(.caption.weight(.semibold))
                        }
                        .foregroundStyle(NapoliTheme.crimson)
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(NapoliTheme.crimson.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }

                    Button {
                        Task {
                            await store.login(phone: phoneInput, name: nameInput)
                        }
                    } label: {
                        HStack(spacing: 8) {
                            if store.isLoading {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Image(systemName: "arrow.left.circle.fill")
                                Text("כניסה למערכת המשלוחים")
                            }
                        }
                        .font(.headline.weight(.bold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(NapoliTheme.crimson)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .disabled(store.isLoading)
                }
                .padding(20)
                .background(NapoliTheme.cardWhite)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(NapoliTheme.border, lineWidth: 1))
                .shadow(color: NapoliTheme.espresso.opacity(0.06), radius: 10, y: 4)
                .padding(.horizontal, 16)
            }
            NapoliLegalLinks()
            .padding(.bottom, 32)
        }
        .background(NapoliTheme.cream.ignoresSafeArea())
    }
}
