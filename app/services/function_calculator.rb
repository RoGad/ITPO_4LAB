require_relative '../models/calculation_inputs'

# Сервис для вычисления функции
class FunctionCalculator
  RELATIVE_ERROR_THRESHOLD = 7e-7

  # Основная формула: (a · x² + b · x + c) / (d · x + f)
  def self.calculate(inputs, precision = 6)
    a = inputs.a
    b = inputs.b
    c = inputs.c
    d = inputs.d
    f = inputs.f
    x = inputs.x

    numerator = a * x * x + b * x + c
    denominator = d * x + f

    if denominator.abs < 0.0001
      raise 'Деление на ноль!'
    end

    result = numerator / denominator
    
    {
      value: result.round(precision),
      value_full: result,
      numerator: numerator.round(precision),
      denominator: denominator.round(precision),
      is_valid: result.finite?,
      precision: precision
    }
  end

  # Эталонное вычисление с большей точностью
  def self.calculate_reference(inputs)
    a = inputs.a
    b = inputs.b
    c = inputs.c
    d = inputs.d
    f = inputs.f
    x = inputs.x

    numerator = a * x * x + b * x + c
    denominator = d * x + f

    if denominator.abs < 0.0001
      raise 'Деление на ноль!'
    end

    result = numerator / denominator
    result.round(7)
  end

  # Вычисление относительной погрешности
  def self.calculate_relative_error(result, reference)
    return 0.0 if reference.abs < 1e-10
    ((result - reference) / reference).abs * 100
  end

  # Проверка погрешности
  def self.check_error_threshold(result, reference)
    return true if reference.abs < 1e-10
    relative_error = ((result - reference) / reference).abs
    relative_error <= RELATIVE_ERROR_THRESHOLD
  end

  # Полный расчет с анализом погрешности
  def self.full_calculation(inputs, precision = 6)
    result = calculate(inputs, precision)
    reference = calculate_reference(inputs)
    relative_error = calculate_relative_error(result[:value], reference)
    within_threshold = check_error_threshold(result[:value], reference)

    {
      parameters: inputs.to_hash,
      result: result[:value],
      result_full: result[:value_full],
      reference: reference,
      relative_error: relative_error,
      relative_error_formatted: sprintf("%.4e", relative_error),
      within_threshold: within_threshold,
      threshold: RELATIVE_ERROR_THRESHOLD,
      precision: precision,
      numerator: result[:numerator],
      denominator: result[:denominator]
    }
  end
end


