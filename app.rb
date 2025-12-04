require 'sinatra'
require 'json'

# Загружаем модели и сервисы
require_relative 'app/models/calculation_inputs'
require_relative 'app/models/argument_constraints'
require_relative 'app/services/validator'
require_relative 'app/services/function_calculator'
require_relative 'app/services/file_processor'

# Основное приложение
class App < Sinatra::Base
  set :public_folder, File.dirname(__FILE__) + '/public'
  set :views, File.dirname(__FILE__) + '/app/views'
  
  enable :sessions

  # Главная страница
  get '/' do
    @constraints = Validator.constraints
    erb :'calculator/index.html'
  end

  # Вычисление функции
  post '/calculate' do
    content_type :json
    
    begin
      # Получаем параметры
      inputs = CalculationInputs.new(
        a: params[:a].to_f,
        b: params[:b].to_f,
        c: params[:c].to_f,
        d: params[:d].to_f,
        f: params[:f].to_f,
        x: params[:x].to_f
      )
      
      precision = (params[:precision] || 6).to_i

      # Валидация
      Validator.validate_all(inputs)

      # Вычисление
      result = FunctionCalculator.full_calculation(inputs, precision)
      
      {
        success: true,
        result: result,
        parameters: inputs.to_hash,
        precision: precision
      }.to_json
      
    rescue => e
      status 422
      { success: false, error: e.message }.to_json
    end
  end

  # Валидация отдельного параметра
  post '/validate' do
    content_type :json
    
    begin
      param_name = params[:param]
      value = params[:value].to_f
      
      Validator.validate_value(value, param_name)
      
      { success: true, valid: true, value: value }.to_json
    rescue => e
      { success: true, valid: false, error: e.message }.to_json
    end
  end

  # Корректировка значения параметра
  post '/adjust' do
    content_type :json
    
    begin
      param_name = params[:param]
      value = params[:value].to_f
      
      adjusted = Validator.validate_and_adjust_value(value, param_name)
      
      { success: true, original: value, adjusted: adjusted }.to_json
    rescue => e
      { success: false, error: e.message }.to_json
    end
  end

  # Загрузка примеров
  post '/load_examples' do
    content_type :json
    
    begin
      examples_type = params[:type]
      examples = FileProcessor.get_examples(examples_type)
      
      if examples.empty?
        raise "Неизвестный тип примеров: #{examples_type}"
      end

      precision = (params[:precision] || 6).to_i
      
      results = examples.map do |example|
        begin
          inputs = FileProcessor.inputs_from_hash(example[:inputs])
          
          # Для тестов, которые должны упасть, ловим ошибку
          if example[:should_pass] == false
            begin
              Validator.validate_all(inputs)
              result = FunctionCalculator.full_calculation(inputs, precision)
              {
                example: example,
                result: result,
                error: nil,
                passed: false,
                message: "Ожидалась ошибка, но вычисление прошло успешно"
              }
            rescue => e
              {
                example: example,
                result: nil,
                error: e.message,
                passed: true,
                message: "Ошибка перехвачена: #{e.message}"
              }
            end
          else
            result = FunctionCalculator.full_calculation(inputs, precision)
            
            # Проверка с эталонным результатом
            if example[:reference_result]
              error_check = (result[:result] - example[:reference_result]).abs
              within_error = error_check <= (example[:max_allowed_error] || 0.01)
              {
                example: example,
                result: result,
                error: nil,
                reference_check: {
                  expected: example[:reference_result],
                  actual: result[:result],
                  difference: error_check,
                  within_threshold: within_error
                }
              }
            else
              {
                example: example,
                result: result,
                error: nil
              }
            end
          end
        rescue => e
          {
            example: example,
            result: nil,
            error: e.message
          }
        end
      end

      { success: true, type: examples_type, results: results }.to_json
    rescue => e
      status 422
      { success: false, error: e.message }.to_json
    end
  end

  # Загрузка одного примера
  get '/example/:type/:id' do
    content_type :json
    
    begin
      examples = FileProcessor.get_examples(params[:type])
      example = examples.find { |e| e[:id] == params[:id].to_i }
      
      if example
        { success: true, example: example }.to_json
      else
        status 404
        { success: false, error: "Пример не найден" }.to_json
      end
    rescue => e
      status 422
      { success: false, error: e.message }.to_json
    end
  end

  # Получение ограничений
  get '/constraints' do
    content_type :json
    
    constraints_hash = Validator.constraints.transform_values(&:to_hash)
    { success: true, constraints: constraints_hash }.to_json
  end

  # Скачивание тестовых файлов
  get '/download_test_files' do
    examples = FileProcessor.test_examples
    data = examples.map do |e|
      inputs = e[:inputs]
      "a=#{inputs[:a]},b=#{inputs[:b]},c=#{inputs[:c]},d=#{inputs[:d]},f=#{inputs[:f]},x=#{inputs[:x]}"
    end.join("\n")
    
    content_type 'text/plain'
    attachment 'test_examples.txt'
    data
  end

  # Скачивание контрольных примеров
  get '/download_control_files' do
    examples = FileProcessor.control_examples
    data = examples.map do |e|
      inputs = e[:inputs]
      "a=#{inputs[:a]},b=#{inputs[:b]},c=#{inputs[:c]},d=#{inputs[:d]},f=#{inputs[:f]},x=#{inputs[:x]},ref=#{e[:reference_result]}"
    end.join("\n")
    
    content_type 'text/plain'
    attachment 'control_examples.txt'
    data
  end
end

# Запускаем приложение если файл запущен напрямую
if __FILE__ == $0
  App.run!
end


