require_relative '../models/argument_constraints'

# Сервис для валидации входных данных
class Validator
  CONSTRAINTS = {
    a: ArgumentConstraints.new(min: 0.01, max: 1.01, step: 0.01, name: 'a'),
    b: ArgumentConstraints.new(min: 1, max: 314, step: 3.141592, name: 'b'),
    c: ArgumentConstraints.new(min: 18, max: 20, step: 0.4, name: 'c'),
    d: ArgumentConstraints.new(min: -0.02, max: 1.414213, step: 0.02, name: 'd'),
    f: ArgumentConstraints.new(min: 0.0, max: 0.4, step: 0.001, name: 'f'),
    x: ArgumentConstraints.new(min: 1.442249, max: 1.442249, step: 0, name: 'x')
  }.freeze

  def self.constraints
    CONSTRAINTS
  end

  def self.validate_range(value, constraint)
    epsilon = 1e-9
    value >= constraint.min - epsilon && value <= constraint.max + epsilon
  end

  def self.validate_step(value, constraint)
    return true if constraint.step == 0 || constraint.step.abs < 1e-10

    n = ((value - constraint.min) / constraint.step).round
    reconstructed = constraint.min + n * constraint.step
    epsilon = 1e-6

    (value - reconstructed).abs < epsilon
  end

  def self.validate_value(value, param_name)
    constraint = CONSTRAINTS[param_name.to_sym]
    raise "Неизвестный параметр: #{param_name}" unless constraint

    unless validate_range(value, constraint)
      raise "Значение #{param_name}=#{value.round(6)} выходит за допустимый диапазон [#{constraint.min.round(6)}; #{constraint.max.round(6)}]"
    end

    if constraint.step > 0 && !validate_step(value, constraint)
      raise "Значение #{param_name}=#{value.round(6)} не соответствует шагу #{constraint.step.round(6)}"
    end

    value
  end

  def self.validate_and_adjust_value(value, param_name)
    constraint = CONSTRAINTS[param_name.to_sym]
    raise "Неизвестный параметр: #{param_name}" unless constraint

    original_value = value.to_f

    # Корректируем значение в пределы диапазона
    if original_value < constraint.min
      return constraint.min
    end

    if original_value > constraint.max
      return constraint.max
    end

    # Если шаг равен 0, возвращаем значение как есть
    return original_value if constraint.step == 0 || constraint.step.abs < 1e-10

    # Корректируем к ближайшему допустимому значению
    steps_from_min = ((original_value - constraint.min) / constraint.step).round
    adjusted_from_min = constraint.min + steps_from_min * constraint.step

    steps_from_max = ((constraint.max - original_value) / constraint.step).round
    adjusted_from_max = constraint.max - steps_from_max * constraint.step

    diff_min = (original_value - adjusted_from_min).abs
    diff_max = (original_value - adjusted_from_max).abs
    
    final_value = diff_min <= diff_max ? adjusted_from_min : adjusted_from_max

    # Ограничиваем результат в пределах диапазона
    final_value = [final_value, constraint.min].max
    final_value = [final_value, constraint.max].min

    final_value
  end

  def self.validate_all(inputs)
    [:a, :b, :c, :d, :f, :x].each do |param|
      value = inputs.send(param)
      validate_value(value, param)
    end
    true
  end
end


