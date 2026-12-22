import SwiftUI

struct FoodWebPanel: View {
  let survey: FoodWebSurvey
  @State private var selected: Species?
  @Environment(\.dynamicTypeSize) private var textSize

  private var focus: FoodWebSurvey.Entry? {
    survey.entries.first { $0.id == selected } ?? survey.entries.first
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      ViewThatFits(in: .horizontal) {
        HStack {
          heading
          Spacer(minLength: 12)
          nutrients
        }
        VStack(alignment: .leading, spacing: 4) {
          heading
          nutrients
        }
      }
      if let focus {
        LazyVGrid(
          columns: [GridItem(.adaptive(minimum: textSize.isAccessibilitySize ? 290 : 164))],
          spacing: 7
        ) {
          ForEach(survey.entries) { row in
            species(row, active: focus.id == row.id)
          }
        }
        VStack(alignment: .leading, spacing: 5) {
          Text(focus.kind.displayName + " · " + focus.status)
            .font(.subheadline.bold()).foregroundStyle(focus.stock.absent ? Color.orange : .tissue)
          if let cause = focus.cause {
            Text(cause).font(.caption).foregroundStyle(.white.opacity(0.85))
          }
          if !focus.trend.isEmpty {
            Text(focus.trend).font(.caption.monospacedDigit()).foregroundStyle(.white.opacity(0.85))
          }
          Text(focus.diet + " " + focus.advice).font(.footnote)
          if focus.stock.pressure.dominant != nil {
            Text("La percentuale indica la pressione dei colpi recenti su questa specie.")
              .font(.caption).foregroundStyle(.white.opacity(0.72))
          }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
      } else {
        Text("Avvicinati a una specie per seguirne la dieta e gli adattamenti.").font(.footnote)
      }
    }
  }

  private var heading: some View {
    Text("RETE TROFICA").font(.caption.bold()).tracking(1.5).foregroundStyle(Color.tissue)
  }

  private var nutrients: some View {
    HStack(spacing: 10) {
      Label("Semi \(survey.ripe)/\(survey.supply)", systemImage: "leaf.fill")
        .foregroundStyle(survey.ripe < survey.supply ? Color.orange : .tissue)
      Text("+\(Int(survey.energy.rounded())) energia per seme")
    }.font(.caption.monospacedDigit()).fixedSize(horizontal: false, vertical: true)
  }

  private func species(_ row: FoodWebSurvey.Entry, active: Bool) -> some View {
    let stock = row.stock
    let pigment = stock.shortage >= 0.5 ? Color.orange : Color.tissue
    return Button {
      selected = row.id
    } label: {
      VStack(spacing: 5) {
        HStack(spacing: 3) {
          Text(row.kind.displayName)
          Spacer(minLength: 2)
          Text("\(stock.living)/\(stock.capacity)").monospacedDigit()
        }.font(.footnote.weight(.medium))
        ProgressView(value: Double(stock.living), total: Double(stock.capacity))
          .tint(pigment)
      }
      .padding(.horizontal, 10).frame(minHeight: 44)
      .background(active ? Color.tissue.opacity(0.14) : Color.lagoonInk.opacity(0.6),
                  in: RoundedRectangle(cornerRadius: 10))
      .overlay {
        RoundedRectangle(cornerRadius: 10).stroke(active ? pigment : .clear, lineWidth: 1.2)
      }
    }
    .buttonStyle(.plain)
    .accessibilityLabel(row.kind.displayName)
    .accessibilityValue("\(stock.living) vivi su \(stock.capacity). " + row.status)
    .accessibilityHint("Mostra dieta e contromisure")
    .accessibilityAddTraits(active ? .isSelected : [])
  }
}
