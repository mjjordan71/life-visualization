#!/usr/bin/env ruby
# frozen_string_literal: true

# Life Weeks Visualizer
# ---------------------
# Een applicatie die visualiseert hoeveel weken je hebt geleefd
# en hoeveel weken je nog te gaan hebt (uitgaande van 80 jaar).

require 'date'

# === CONFIGURATIE ===
# Levensverwachting in jaren
LIFE_EXPECTANCY_YEARS = 80
# Aantal weken per jaar (gemiddeld)
WEEKS_PER_YEAR = 52
# Totaal aantal weken in een leven van 80 jaar
TOTAL_LIFE_WEEKS = LIFE_EXPECTANCY_YEARS * WEEKS_PER_YEAR

# Pensioenleeftijd: 67 jaar en 9 maanden
RETIREMENT_AGE_YEARS = 67
RETIREMENT_AGE_MONTHS = 9
# Bereken pensioenleeftijd in weken (67 jaar + 9 maanden = 67.75 jaar)
RETIREMENT_AGE_WEEKS = (RETIREMENT_AGE_YEARS * WEEKS_PER_YEAR) +
                       ((RETIREMENT_AGE_MONTHS / 12.0) * WEEKS_PER_YEAR).round

# === VISUALISATIE SYMBOLEN ===
# Symbolen voor de grid weergave
SYMBOL_LIVED = '●'           # Gevulde cirkel voor geleefde weken
SYMBOL_UNTIL_RETIREMENT = '●' # Gevulde cirkel voor weken tot pensioen
SYMBOL_RETIREMENT = '○'      # Lege cirkel voor pensioen weken
SYMBOL_CURRENT = '◐'         # Half gevuld voor huidige week

# === ANSI KLEUREN ===
# ANSI escape codes voor terminal kleuren
# Deze werken in de meeste moderne terminals (macOS, Linux, Windows Terminal)
module Colors
  # Reset alle styling
  RESET = "\e[0m"

  # Voorgrondkleuren
  GREEN = "\e[32m"       # Groen voor geleefde weken
  GRAY = "\e[90m"        # Donkergrijs voor weken tot pensioen
  LIGHT_GRAY = "\e[37m"  # Lichtgrijs voor pensioen weken
  YELLOW = "\e[33m"      # Geel voor huidige week
  CYAN = "\e[36m"        # Cyaan voor labels
  WHITE = "\e[97m"       # Wit voor tekst
  DIM = "\e[2m"          # Gedimd voor subtiele elementen

  # Hulpmethode om tekst te kleuren
  def self.colorize(text, color)
    "#{color}#{text}#{RESET}"
  end
end

# === INPUT VALIDATIE ===

# Valideert en parseert een geboortedatum string in DD-MM-YYYY formaat.
#
# @param date_string [String] de ingevoerde datum string
# @return [Date, nil] een Date object als geldig, anders nil
def parse_birthdate(date_string)
  # Controleer eerst of het formaat klopt met een regex
  # Dit voorkomt dat Date.strptime rare inputs accepteert
  unless date_string.match?(/^\d{2}-\d{2}-\d{4}$/)
    puts "Fout: Gebruik het formaat DD-MM-YYYY (bijv. 15-03-1990)"
    return nil
  end

  # Probeer de datum te parsen
  begin
    date = Date.strptime(date_string, '%d-%m-%Y')
  rescue Date::Error
    puts "Fout: Ongeldige datum. Controleer dag, maand en jaar."
    return nil
  end

  # Controleer of de datum niet in de toekomst ligt
  if date > Date.today
    puts "Fout: Geboortedatum kan niet in de toekomst liggen."
    return nil
  end

  # Controleer of de datum niet te ver in het verleden ligt
  # (meer dan 120 jaar geleden is onwaarschijnlijk)
  if date < Date.today - (120 * 365)
    puts "Fout: Geboortedatum lijkt onrealistisch ver in het verleden."
    return nil
  end

  date
end

# Vraagt de gebruiker om een geboortedatum en blijft vragen tot een geldige
# datum is ingevoerd.
#
# @return [Date] een geldige geboortedatum
def get_birthdate_from_user
  loop do
    print "Voer je geboortedatum in (DD-MM-YYYY): "
    input = gets.chomp.strip

    # Sta toe om af te sluiten
    if input.downcase == 'exit' || input.downcase == 'quit'
      puts "Tot ziens!"
      exit
    end

    date = parse_birthdate(input)
    return date if date

    puts # Lege regel voor leesbaarheid
  end
end

# === BEREKENINGEN ===

# Berekent het aantal weken tussen twee datums.
#
# @param start_date [Date] begindatum
# @param end_date [Date] einddatum
# @return [Integer] aantal volledige weken
def weeks_between(start_date, end_date)
  days = (end_date - start_date).to_i
  days / 7
end

# Berekent alle relevante statistieken voor een geboortedatum.
#
# @param birthdate [Date] de geboortedatum
# @return [Hash] hash met :weeks_lived, :weeks_remaining, :percentage_lived
def calculate_life_stats(birthdate)
  today = Date.today

  # Aantal weken geleefd
  weeks_lived = weeks_between(birthdate, today)

  # Resterende weken (kan negatief zijn als je ouder bent dan 80)
  weeks_remaining = TOTAL_LIFE_WEEKS - weeks_lived
  weeks_remaining = 0 if weeks_remaining.negative?

  # Percentage geleefd
  percentage_lived = (weeks_lived.to_f / TOTAL_LIFE_WEEKS * 100).round(1)
  # Cap op 100% voor weergave
  percentage_lived = 100.0 if percentage_lived > 100

  # Huidige leeftijd in jaren
  age_years = ((today - birthdate).to_i / 365.25).floor

  # Weken tot pensioen berekening
  weeks_until_retirement = RETIREMENT_AGE_WEEKS - weeks_lived
  weeks_until_retirement = 0 if weeks_until_retirement.negative?

  # Weken na pensioen (vrije tijd)
  weeks_after_retirement = TOTAL_LIFE_WEEKS - RETIREMENT_AGE_WEEKS
  weeks_after_retirement = 0 if weeks_after_retirement.negative?

  {
    weeks_lived: weeks_lived,
    weeks_remaining: weeks_remaining,
    weeks_until_retirement: weeks_until_retirement,
    weeks_after_retirement: weeks_after_retirement,
    retirement_week: RETIREMENT_AGE_WEEKS,
    total_weeks: TOTAL_LIFE_WEEKS,
    percentage_lived: percentage_lived,
    age_years: age_years,
    birthdate: birthdate
  }
end

# === OUTPUT ===

# Toont de basisstatistieken in de terminal.
#
# @param stats [Hash] de berekende statistieken
def display_stats(stats)
  puts
  puts "=" * 50
  puts "         JOUW LEVENSWEKEN OVERZICHT"
  puts "=" * 50
  puts
  puts "Geboortedatum:        #{stats[:birthdate].strftime('%d-%m-%Y')}"
  puts "Huidige leeftijd:     #{stats[:age_years]} jaar"
  puts
  puts "-" * 50
  puts
  puts "Weken geleefd:        #{stats[:weeks_lived].to_s.rjust(5)} weken"
  puts "Weken nog te leven:   #{stats[:weeks_remaining].to_s.rjust(5)} weken"
  puts "  - tot pensioen:     #{stats[:weeks_until_retirement].to_s.rjust(5)} weken"
  puts "  - na pensioen:      #{stats[:weeks_after_retirement].to_s.rjust(5)} weken"
  puts
  puts "Totaal (80 jaar):     #{stats[:total_weeks].to_s.rjust(5)} weken"
  puts
  puts "Voortgang:            #{stats[:percentage_lived]}%"
  puts
  puts "=" * 50
end

# === GRID VISUALISATIE ===

# Genereert een gekleurd symbool voor een specifieke week.
# Onderscheidt vier categorieën: geleefd, huidig, tot pensioen, na pensioen.
#
# @param week_number [Integer] het weeknummer (0-indexed)
# @param weeks_lived [Integer] aantal weken dat al geleefd is
# @return [String] het gekleurde symbool
def week_symbol(week_number, weeks_lived)
  if week_number < weeks_lived
    # Geleefde week - groen gevuld symbool
    Colors.colorize(SYMBOL_LIVED, Colors::GREEN)
  elsif week_number == weeks_lived
    # Huidige week - geel half-gevuld symbool
    Colors.colorize(SYMBOL_CURRENT, Colors::YELLOW)
  elsif week_number < RETIREMENT_AGE_WEEKS
    # Week tot pensioen - donkergrijs gevuld symbool
    Colors.colorize(SYMBOL_UNTIL_RETIREMENT, Colors::GRAY)
  else
    # Week na pensioen - lichtgrijs leeg symbool
    Colors.colorize(SYMBOL_RETIREMENT, Colors::LIGHT_GRAY)
  end
end

# Tekent de volledige grid met alle levensweken.
# Elke rij representeert één jaar (52 weken).
#
# @param stats [Hash] de berekende statistieken
def display_grid(stats)
  weeks_lived = stats[:weeks_lived]

  puts
  puts Colors.colorize("=" * 60, Colors::DIM)
  puts Colors.colorize("                    LEVENSWEKEN GRID", Colors::WHITE)
  puts Colors.colorize("        Elke rij = 1 jaar | Elke #{SYMBOL_LIVED} of #{SYMBOL_RETIREMENT} = 1 week", Colors::DIM)
  puts Colors.colorize("=" * 60, Colors::DIM)
  puts

  # Teken de grid per jaar
  LIFE_EXPECTANCY_YEARS.times do |year|
    # Label voor het jaar (rechtstreeks uitgelijnd)
    year_label = "#{(year + 1).to_s.rjust(2)}│ "
    print Colors.colorize(year_label, Colors::CYAN)

    # Teken 52 weken voor dit jaar
    WEEKS_PER_YEAR.times do |week|
      # Bereken het absolute weeknummer
      absolute_week = (year * WEEKS_PER_YEAR) + week

      # Print het symbool voor deze week
      print week_symbol(absolute_week, weeks_lived)
    end

    # Markeer speciale jaren met een indicator
    current_year = stats[:age_years]
    retirement_year = RETIREMENT_AGE_YEARS

    if year == current_year
      print Colors.colorize("  ◄ nu (#{current_year} jaar)", Colors::YELLOW)
    elsif year == retirement_year
      print Colors.colorize("  ◄ pensioen (#{RETIREMENT_AGE_YEARS}j #{RETIREMENT_AGE_MONTHS}m)", Colors::CYAN)
    end

    puts # Nieuwe regel na elke jaar-rij
  end

  puts
  puts Colors.colorize("=" * 60, Colors::DIM)
end

# Toont een legenda die de symbolen uitlegt.
def display_legend
  puts
  puts "Legenda:"
  puts "  #{Colors.colorize(SYMBOL_LIVED, Colors::GREEN)}  = Geleefde week"
  puts "  #{Colors.colorize(SYMBOL_CURRENT, Colors::YELLOW)}  = Huidige week"
  puts "  #{Colors.colorize(SYMBOL_UNTIL_RETIREMENT, Colors::GRAY)}  = Week tot pensioen"
  puts "  #{Colors.colorize(SYMBOL_RETIREMENT, Colors::LIGHT_GRAY)}  = Week na pensioen"
  puts
end

# Toont een compacte voortgangsbalk.
#
# @param stats [Hash] de berekende statistieken
def display_progress_bar(stats)
  bar_width = 50
  filled = (stats[:percentage_lived] / 100.0 * bar_width).round
  empty = bar_width - filled

  bar = Colors.colorize('█' * filled, Colors::GREEN) +
        Colors.colorize('░' * empty, Colors::GRAY)

  puts "Voortgang: [#{bar}] #{stats[:percentage_lived]}%"
  puts
end

# === MAIN PROGRAMMA ===

# Dit is het startpunt van het programma
def main
  puts
  puts "╔════════════════════════════════════════════════╗"
  puts "║        LIFE WEEKS VISUALIZER                   ║"
  puts "║   Hoeveel weken heb je al geleefd?             ║"
  puts "╚════════════════════════════════════════════════╝"
  puts
  puts "Dit programma berekent hoeveel weken je hebt geleefd"
  puts "en hoeveel je er nog te gaan hebt (uitgaande van 80 jaar)."
  puts
  puts "(Typ 'exit' om af te sluiten)"
  puts

  # Stap 1: Vraag geboortedatum
  birthdate = get_birthdate_from_user

  # Stap 2: Bereken statistieken
  stats = calculate_life_stats(birthdate)

  # Stap 3: Toon basisstatistieken
  display_stats(stats)

  # Stap 4: Toon de visuele grid
  display_grid(stats)

  # Stap 5: Toon legenda en voortgangsbalk
  display_legend
  display_progress_bar(stats)
end

# Start het programma alleen als dit bestand direct wordt uitgevoerd
# (niet wanneer het wordt ge-required door een ander bestand)
if __FILE__ == $PROGRAM_NAME
  main
end
